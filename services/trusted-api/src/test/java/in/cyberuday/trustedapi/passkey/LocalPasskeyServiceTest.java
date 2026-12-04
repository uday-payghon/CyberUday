package in.cyberuday.trustedapi.passkey;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import in.cyberuday.trustedapi.auth.*;
import in.cyberuday.trustedapi.referral.ReferralService;
import java.time.*;
import java.util.*;
import org.junit.jupiter.api.Test;

class LocalPasskeyServiceTest {
    final PasskeyCredentials credentials=mock(PasskeyCredentials.class);
    final FirebaseAdminTokenDecoder firebase=mock(FirebaseAdminTokenDecoder.class);
    final ReferralService referrals=mock(ReferralService.class);
    final Instant now=Instant.parse("2026-11-11T00:00:00Z");
    final AuthenticationContext actor=AuthenticationContext.from(new VerifiedIdentity("verified-uid",Set.of(),now,now.plusSeconds(3600)));
    LocalPasskeyService service(Clock clock) {return new LocalPasskeyService(credentials,firebase,referrals,new ObjectMapper(),"http://localhost:8881",clock);}
    void password(long age,String provider) {
        when(firebase.decode("opaque-test-token",true)).thenReturn(new FirebaseVerifiedToken(actor.uid(),
                Map.of("auth_time",now.minusSeconds(age).getEpochSecond(),"firebase",Map.of("sign_in_provider",provider)),now,now.plusSeconds(3600)));
    }
    @Test void registrationRequiresRecentPasswordAndServerScope() {
        password(301,"password");assertThrows(Exception.class,()->service(Clock.fixed(now,ZoneOffset.UTC)).registration(actor,LocalPasskeyService.Portal.TEAM,"opaque-test-token"));
        password(0,"custom");assertThrows(Exception.class,()->service(Clock.fixed(now,ZoneOffset.UTC)).registration(actor,LocalPasskeyService.Portal.TEAM,"opaque-test-token"));
        verifyNoInteractions(referrals,credentials);
    }
    @Test void membershipAloneOrWrongPortalCannotEnroll() {
        password(0,"password");when(referrals.access(eq(actor),anyString())).thenReturn(new ReferralService.SessionAccess(actor.uid(),List.of(),List.of()));
        assertThrows(Exception.class,()->service(Clock.fixed(now,ZoneOffset.UTC)).registration(actor,LocalPasskeyService.Portal.TEAM,"opaque-test-token"));
        verifyNoInteractions(credentials);
    }
    @Test void optionsBindVerifiedUidAndRequireUvAndPlatformAuthenticator() throws Exception {
        password(0,"password");when(referrals.access(eq(actor),anyString())).thenReturn(new ReferralService.SessionAccess(actor.uid(),List.of(UUID.randomUUID()),List.of()));
        var options=service(Clock.fixed(now,ZoneOffset.UTC)).registration(actor,LocalPasskeyService.Portal.TEAM,"opaque-test-token");
        var tree=new ObjectMapper().valueToTree(options.options());
        assertEquals(actor.uid(),tree.at("/publicKey/user/name").asText());
        assertEquals("required",tree.at("/publicKey/authenticatorSelection/userVerification").asText());
        assertEquals("platform",tree.at("/publicKey/authenticatorSelection/authenticatorAttachment").asText());
        assertEquals("localhost",tree.at("/publicKey/rp/id").asText());
    }
    @Test void failedChallengeIsConsumedAndCannotBeReplayed() throws Exception {
        var s=service(Clock.fixed(now,ZoneOffset.UTC));var o=s.authentication(LocalPasskeyService.Portal.TEAM);
        assertThrows(Exception.class,()->s.authenticate(LocalPasskeyService.Portal.TEAM,o.requestId(),"{}"));
        assertThrows(Exception.class,()->s.authenticate(LocalPasskeyService.Portal.TEAM,o.requestId(),"{}"));verifyNoInteractions(firebase,referrals);
    }
    @Test void expiredChallengesCannotMintTokens() throws Exception {
        Clock clock=mock(Clock.class);when(clock.instant()).thenReturn(now);
        var s=service(clock);var o=s.authentication(LocalPasskeyService.Portal.TEAM);
        when(clock.instant()).thenReturn(now.plusSeconds(121));
        assertThrows(Exception.class,()->s.authenticate(LocalPasskeyService.Portal.TEAM,o.requestId(),"{}"));verifyNoInteractions(firebase,referrals);
    }
    @Test void challengesAreBoundedAndWrongPortalFailsClosed() throws Exception {
        var s=service(Clock.fixed(now,ZoneOffset.UTC));var o=s.authentication(LocalPasskeyService.Portal.TEAM);
        assertThrows(Exception.class,()->s.authenticate(LocalPasskeyService.Portal.CELL,o.requestId(),"{}"));
        for(int i=1;i<60;i++)s.authentication(LocalPasskeyService.Portal.TEAM);
        assertThrows(IllegalStateException.class,()->s.authentication(LocalPasskeyService.Portal.TEAM));verifyNoInteractions(firebase,referrals);
    }
    @Test void rejectsNonLocalRelyingPartyConfiguration() {
        assertThrows(IllegalArgumentException.class,()->new LocalPasskeyService(credentials,firebase,referrals,new ObjectMapper(),"https://cyberuday.in",Clock.systemUTC()));
    }
}
