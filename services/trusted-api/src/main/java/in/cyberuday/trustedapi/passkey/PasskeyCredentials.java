package in.cyberuday.trustedapi.passkey;

import com.yubico.webauthn.CredentialRepository;
import com.yubico.webauthn.RegisteredCredential;
import com.yubico.webauthn.data.*;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("passkeys-local")
public class PasskeyCredentials implements CredentialRepository {
    private final JdbcTemplate jdbc;
    public PasskeyCredentials(JdbcTemplate jdbc) { this.jdbc = jdbc; }
    private record Entry(String uid, String handle, RegisteredCredential credential) { }
    private List<Entry> entries(String where, Object... args) {
        return jdbc.query("SELECT * FROM trusted_local_passkey WHERE NOT revoked AND " + where,
                (r,n) -> new Entry(r.getString("principal_uid"), r.getString("user_handle"),
                        RegisteredCredential.builder().credentialId(bytes(r.getString("credential_id")))
                        .userHandle(bytes(r.getString("user_handle")))
                        .publicKeyCose(bytes(r.getString("public_key_cose")))
                        .signatureCount(r.getLong("signature_count")).build()), args);
    }
    private static ByteArray bytes(String value) {
        try { return ByteArray.fromBase64Url(value); } catch (Exception e) { throw new IllegalArgumentException("Invalid credential metadata."); }
    }
    @Override public Set<PublicKeyCredentialDescriptor> getCredentialIdsForUsername(String uid) {
        Set<PublicKeyCredentialDescriptor> result = new HashSet<>();
        for (var e : entries("principal_uid=?", uid)) result.add(PublicKeyCredentialDescriptor.builder().id(e.credential().getCredentialId()).build());
        return result;
    }
    @Override public Optional<ByteArray> getUserHandleForUsername(String uid) {
        return entries("principal_uid=?", uid).stream().findFirst().map(e -> bytes(e.handle()));
    }
    @Override public Optional<String> getUsernameForUserHandle(ByteArray handle) {
        return entries("user_handle=?", handle.getBase64Url()).stream().findFirst().map(Entry::uid);
    }
    @Override public Optional<RegisteredCredential> lookup(ByteArray id, ByteArray handle) {
        return entries("credential_id=? AND user_handle=?", id.getBase64Url(), handle.getBase64Url()).stream().findFirst().map(Entry::credential);
    }
    @Override public Set<RegisteredCredential> lookupAll(ByteArray id) {
        Set<RegisteredCredential> result = new HashSet<>();
        entries("credential_id=?", id.getBase64Url()).forEach(e -> result.add(e.credential()));
        return result;
    }
    public void save(String uid, ByteArray handle, ByteArray id, ByteArray key, long count) {
        if (getCredentialIdsForUsername(uid).size() >= 5) throw new IllegalArgumentException("Credential limit reached.");
        jdbc.update("INSERT INTO trusted_local_passkey(credential_id,principal_uid,user_handle,public_key_cose,signature_count) VALUES (?,?,?,?,?)",
                id.getBase64Url(), uid, handle.getBase64Url(), key.getBase64Url(), count);
    }
    public void counter(ByteArray id, long oldCount, long count) {
        if (jdbc.update("UPDATE trusted_local_passkey SET signature_count=? WHERE credential_id=? AND signature_count=? AND NOT revoked",
                count, id.getBase64Url(), oldCount) != 1) throw new IllegalArgumentException("Credential unavailable.");
    }
    public void revoke(String uid) { jdbc.update("UPDATE trusted_local_passkey SET revoked=true WHERE principal_uid=?", uid); }
}
