package in.cyberuday.trustedapi.passkey;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.yubico.webauthn.*;
import com.yubico.webauthn.data.*;
import in.cyberuday.trustedapi.auth.*;
import in.cyberuday.trustedapi.authorization.AuthorizationDeniedException;
import in.cyberuday.trustedapi.referral.ReferralService;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.time.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

/** Single-process, bounded local ceremonies. Restart drops challenges, not public keys.
 * No local ceremony or custom token is a staff permission: R4 is checked again.
 */
@Service
@Profile("passkeys-local")
public final class LocalPasskeyService {
    public enum Portal { TEAM, CELL }
    public record Options(UUID requestId, Object options) { }
    private record Pending(Portal portal, String uid, Instant expires, PublicKeyCredentialCreationOptions registration, AssertionRequest assertion) { }
    private final Map<UUID, Pending> pending = new HashMap<>();
    private final PasskeyCredentials credentials;
    private final FirebaseAdminTokenDecoder firebase;
    private final ReferralService referrals;
    private final ObjectMapper json;
    private final RelyingParty rp;
    private final Clock clock;
    private Instant window = Instant.EPOCH;
    private int issued;
    @org.springframework.beans.factory.annotation.Autowired
    public LocalPasskeyService(PasskeyCredentials credentials, FirebaseAdminTokenDecoder firebase,
            ReferralService referrals, ObjectMapper json, @Value("${cyber-uday.local-browser-origin}") String origin) {
        this(credentials, firebase, referrals, json, origin, Clock.systemUTC());
    }
    LocalPasskeyService(PasskeyCredentials credentials, FirebaseAdminTokenDecoder firebase,
            ReferralService referrals, ObjectMapper json, String origin, Clock clock) {
        if (!origin.matches("http://localhost:[1-9][0-9]{0,4}")) throw new IllegalArgumentException("Local hostname required.");
        this.credentials=credentials; this.firebase=firebase; this.referrals=referrals; this.json=json; this.clock=clock;
        rp=RelyingParty.builder().identity(RelyingPartyIdentity.builder().id("localhost").name("Cyber Uday local staff").build())
                .credentialRepository(credentials).origins(Set.of(origin)).allowOriginPort(false).allowOriginSubdomain(false)
                .attestationConveyancePreference(AttestationConveyancePreference.NONE).build();
    }
    private AuthenticationContext identity(String uid) {
        return AuthenticationContext.from(new VerifiedIdentity(uid, Set.of(), clock.instant(), clock.instant().plusSeconds(60)));
    }
    private void authorize(AuthenticationContext actor, Portal portal) {
        if (actor == null || portal == null) throw new AuthorizationDeniedException();
        var access=referrals.access(actor, UUID.randomUUID().toString());
        if (!actor.uid().equals(access.actorUid()) || (portal==Portal.TEAM ? access.teamIncidents() : access.reviewerIncidents()).isEmpty()) {
            throw new AuthorizationDeniedException();
        }
    }
    private void freshPassword(AuthenticationContext actor, String token) {
        var verified=firebase.decode(token, true);
        Object time=verified.claims().get("auth_time");
        Object provider=verified.claims().get("firebase");
        if (!actor.uid().equals(verified.uid()) || !(time instanceof Number n)
                || n.longValue()>clock.instant().getEpochSecond()+5 || n.longValue()<clock.instant().getEpochSecond()-300
                || !(provider instanceof Map<?,?> m) || !"password".equals(m.get("sign_in_provider"))) {
            throw new AuthorizationDeniedException();
        }
    }
    private UUID reserve(Pending p) {
        var now=clock.instant(); pending.values().removeIf(x -> !x.expires().isAfter(now));
        if (!now.isBefore(window.plusSeconds(60))) { window=now; issued=0; }
        if (pending.size()>=128 || ++issued>60) throw new IllegalStateException("Local ceremony limit reached.");
        var id=UUID.randomUUID();pending.put(id,p);return id;
    }
    private Pending consume(UUID id) {
        var p=pending.remove(id);
        if (p==null || !p.expires().isAfter(clock.instant())) throw new AuthorizationDeniedException();
        return p;
    }
    public synchronized Options registration(AuthenticationContext actor, Portal portal, String token) throws Exception {
        freshPassword(actor,token); authorize(actor,portal);
        // Stable opaque handle even when two enrollment ceremonies overlap.
        byte[] bytes=MessageDigest.getInstance("SHA-256").digest(("cyberuday-local-passkey:"+actor.uid()).getBytes(StandardCharsets.UTF_8));
        var handle=credentials.getUserHandleForUsername(actor.uid()).orElse(new ByteArray(bytes));
        var options=rp.startRegistration(StartRegistrationOptions.builder()
                .user(UserIdentity.builder().name(actor.uid()).displayName("Local staff test account").id(handle).build())
                .authenticatorSelection(AuthenticatorSelectionCriteria.builder().authenticatorAttachment(AuthenticatorAttachment.PLATFORM)
                        .residentKey(ResidentKeyRequirement.REQUIRED).userVerification(UserVerificationRequirement.REQUIRED).build())
                .timeout(120000).build());
        var id=reserve(new Pending(portal,actor.uid(),clock.instant().plusSeconds(120),options,null));
        return new Options(id,json.readTree(options.toCredentialsCreateJson()));
    }
    public synchronized void register(AuthenticationContext actor, Portal portal, String token, UUID id, String response) throws Exception {
        var p=consume(id); freshPassword(actor,token); authorize(actor,portal);
        if (p.registration()==null || p.portal()!=portal || !actor.uid().equals(p.uid()) || response==null || response.length()>32768) {
            throw new AuthorizationDeniedException();
        }
        var result=rp.finishRegistration(FinishRegistrationOptions.builder().request(p.registration())
                .response(PublicKeyCredential.parseRegistrationResponseJson(response)).build());
        credentials.save(actor.uid(), p.registration().getUser().getId(), result.getKeyId().getId(), result.getPublicKeyCose(), result.getSignatureCount());
    }
    public synchronized Options authentication(Portal portal) throws Exception {
        if (portal==null) throw new AuthorizationDeniedException();
        var request=rp.startAssertion(StartAssertionOptions.builder().userVerification(UserVerificationRequirement.REQUIRED).timeout(120000).build());
        var id=reserve(new Pending(portal,null,clock.instant().plusSeconds(120),null,request));
        return new Options(id,json.readTree(request.toCredentialsGetJson()));
    }
    public synchronized String authenticate(Portal portal, UUID id, String response) throws Exception {
        var p=consume(id);
        if (p.assertion()==null || p.portal()!=portal || response==null || response.length()>32768) throw new AuthorizationDeniedException();
        var result=rp.finishAssertion(FinishAssertionOptions.builder().request(p.assertion())
                .response(PublicKeyCredential.parseAssertionResponseJson(response)).build());
        if (!result.isSuccess()) throw new AuthorizationDeniedException();
        // The library verifies the signature, RP ID, origin, challenge and required UV.
        // Only its resolved credential owner is passed to Firebase, never an HTTP UID.
        authorize(identity(result.getUsername()), portal);
        var old=credentials.lookup(result.getCredentialId(), result.getUserHandle()).orElseThrow(AuthorizationDeniedException::new);
        credentials.counter(result.getCredentialId(), old.getSignatureCount(), result.getSignatureCount());
        return firebase.localCustomToken(result.getUsername());
    }
    public synchronized void revoke(AuthenticationContext actor, Portal portal, String token) {
        freshPassword(actor,token); authorize(actor,portal); credentials.revoke(actor.uid());
        pending.values().removeIf(p -> actor.uid().equals(p.uid()));
    }
}
