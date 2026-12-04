package in.cyberuday.trustedapi.referral;

import static org.junit.jupiter.api.Assertions.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.net.URI;
import java.net.http.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.UUID;
import java.util.regex.Pattern;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

/** Real sockets and PostgreSQL; no controller mocks, Firebase calls or provisioning endpoint. */
@SpringBootTest(webEnvironment=SpringBootTest.WebEnvironment.RANDOM_PORT, properties="server.address=127.0.0.1")
@ActiveProfiles({"local","postgres-local","referrals-local"})
@EnabledIfEnvironmentVariable(named="CYBER_UDAY_TRUSTED_API_POSTGRES_URL", matches=".+")
class OrganizationalIdentityHttpIntegrationTest {
    @LocalServerPort int port;
    @Autowired JdbcTemplate jdbc;
    @Autowired OrganizationalPermissionLifecycle lifecycle;
    @Autowired ObjectMapper json;
    UUID incident, team, cell, provenance;
    final HttpClient http = HttpClient.newBuilder().connectTimeout(java.time.Duration.ofSeconds(5)).build();

    @BeforeEach void seed() {
        jdbc.execute("TRUNCATE trusted_local_passkey,trusted_referral_activity,trusted_referral,trusted_referral_grant,"
                + "trusted_referral_incident,trusted_api_idempotency,trusted_api_authorization_audit_event,"
                + "trusted_organization_membership,trusted_principal");
        incident=UUID.randomUUID(); team=UUID.randomUUID(); cell=UUID.randomUUID(); provenance=UUID.randomUUID();
        jdbc.update("INSERT INTO trusted_referral_incident VALUES (?,?,?,'UNKNOWN','UNKNOWN','HIGH','{}')",incident,team,cell);
        member("local-staff",team,"TEAM"); member("local-reviewer",cell,"EXTERNAL_REVIEWER");
        grant("local-staff",team,"TEAM"); grant("local-reviewer",cell,"EXTERNAL_REVIEWER");
    }
    void member(String uid, UUID org, String role) {
        jdbc.update("INSERT INTO trusted_principal (principal_uid,state,provenance) VALUES (?,'ACTIVE',?)",uid,provenance);
        jdbc.update("INSERT INTO trusted_organization_membership (principal_uid,organization_id,operational_role,state,provenance) VALUES (?,?,?,'ACTIVE',?)",uid,org,role,provenance);
    }
    void grant(String uid, UUID org, String role) {
        jdbc.update("INSERT INTO trusted_referral_grant (actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES (?,?,?,?,'ACTIVE',?)",uid,incident,org,role,provenance);
    }
    String token(String uid) throws Exception {
        // Reuse existing local verifier values without duplicating credentials.
        String source=Files.readString(Path.of("src/main/java/in/cyberuday/trustedapi/auth/LocalTestTokenVerifier.java"));
        var match=Pattern.compile("case \"([^\"]+)\" -> identity\\(\""+Pattern.quote(uid)+"\"").matcher(source);
        assertTrue(match.find()); return match.group(1);
    }
    HttpResponse<String> call(String method,String suffix,String uid,String body,String key) throws Exception {
        var request=HttpRequest.newBuilder(URI.create("http://127.0.0.1:"+port+"/api/referrals"+suffix))
                .timeout(java.time.Duration.ofSeconds(10)).header("X-Role","STAFF").header("X-Organization",team.toString());
        if(uid!=null)request.header("Authorization","Bearer "+token(uid));
        if(body!=null)request.header("Content-Type","application/json").header("Idempotency-Key",key);
        return http.send(request.method(method,body==null?HttpRequest.BodyPublishers.noBody():HttpRequest.BodyPublishers.ofString(body)).build(),HttpResponse.BodyHandlers.ofString());
    }
    String create(String key) { return "{\"incidentId\":\""+incident+"\",\"role\":\"STAFF\"}"; }
    String id() throws Exception {
        var response=call("POST","","local-staff",create(""),UUID.randomUUID().toString());
        assertEquals(200,response.statusCode()); return json.readTree(response.body()).get("referralId").asText();
    }
    int count(String table) {return jdbc.queryForObject("SELECT count(*) FROM "+table,Integer.class);}

    @Test void sessionCapabilitiesComeFromPolicyCheckedGrantsNotPortalOrHeaders() throws Exception {
        var teamSession=call("GET","/session","local-staff",null,null);
        assertEquals(200,teamSession.statusCode());
        var t=json.readTree(teamSession.body());
        assertEquals("local-staff",t.get("actorUid").asText());
        assertEquals(incident.toString(),t.get("teamIncidents").get(0).asText());
        assertEquals(0,t.get("reviewerIncidents").size());
        var reviewer=call("GET","/session","local-reviewer",null,null);
        assertEquals(200,reviewer.statusCode());
        var r=json.readTree(reviewer.body());
        assertEquals(0,r.get("teamIncidents").size());
        assertEquals(incident.toString(),r.get("reviewerIncidents").get(0).asText());
        assertEquals(403,call("GET","/session","local-citizen",null,null).statusCode());
        assertEquals(401,call("GET","/session",null,null,null).statusCode());
        assertEquals(0,count("trusted_referral"));
    }

    @Test void sessionCapabilitiesFailClosedAfterMembershipOrGrantRevocation() throws Exception {
        assertTrue(lifecycle.revokeGrant("local-staff",incident));
        assertEquals(403,call("GET","/session","local-staff",null,null).statusCode());
        assertTrue(lifecycle.disableMembership("local-reviewer",cell,"EXTERNAL_REVIEWER",OrganizationalPermissionLifecycle.MembershipState.SUSPENDED));
        assertEquals(403,call("GET","/session","local-reviewer",null,null).statusCode());
        assertEquals(0,count("trusted_referral"));
        assertTrue(jdbc.queryForObject("SELECT count(*) FROM trusted_api_authorization_audit_event WHERE decision='DENY'",Integer.class)>=2);
    }

    @Test void membershipWithoutIndependentCaseGrantCannotDiscoverSessionScope() throws Exception {
        member("local-citizen",team,"TEAM");
        assertEquals(403,call("GET","/session","local-citizen",null,null).statusCode());
        assertEquals(0,count("trusted_referral_activity"));
    }

    @Test void verifiedUidRequiresActiveMembershipAndIndependentCaseGrant() throws Exception {
        // A Firebase-shaped verified citizen context may acquire an operational
        // role ONLY from server provisioning, never from custom client headers.
        member("local-citizen",team,"TEAM");
        assertEquals(403,call("POST","","local-citizen",create(""),UUID.randomUUID().toString()).statusCode());
        assertEquals(0,count("trusted_referral"));
        grant("local-citizen",team,"TEAM");
        assertEquals(200,call("POST","","local-citizen",create(""),UUID.randomUUID().toString()).statusCode());
        assertEquals(1,count("trusted_referral"));
    }
    @Test void suspensionAndRevocationDenySubsequentRequestsAndExactReplay() throws Exception {
        String key=UUID.randomUUID().toString();
        assertEquals(200,call("POST","","local-staff",create(""),key).statusCode());
        assertTrue(lifecycle.disableMembership("local-staff",team,"TEAM",OrganizationalPermissionLifecycle.MembershipState.SUSPENDED));
        assertEquals(403,call("POST","","local-staff",create(""),key).statusCode());
        assertEquals(403,call("GET","","local-staff",null,null).statusCode());
        assertTrue(lifecycle.disableMembership("local-staff",team,"TEAM",OrganizationalPermissionLifecycle.MembershipState.REVOKED));
        assertFalse(lifecycle.disableMembership("local-staff",team,"TEAM",OrganizationalPermissionLifecycle.MembershipState.SUSPENDED));
        assertTrue(lifecycle.disableMembership("local-reviewer",cell,"EXTERNAL_REVIEWER",OrganizationalPermissionLifecycle.MembershipState.REVOKED));
        assertEquals(403,call("GET","","local-reviewer",null,null).statusCode());
        assertEquals(1,count("trusted_referral_activity")); assertEquals(1,count("trusted_api_idempotency"));
        assertTrue(jdbc.queryForObject("SELECT count(*) FROM trusted_api_authorization_audit_event WHERE decision='DENY'",Integer.class)>=3);
    }
    @Test void grantRevocationAndPrincipalRevocationAreDurable() throws Exception {
        String ref=id();
        assertTrue(lifecycle.revokeGrant("local-reviewer",incident));
        assertEquals(403,call("GET","/"+ref,"local-reviewer",null,null).statusCode());
        assertTrue(lifecycle.revokePrincipal("local-staff"));
        assertEquals(403,call("GET","/"+ref,"local-staff",null,null).statusCode());
        assertEquals("REVOKED",jdbc.queryForObject("SELECT state FROM trusted_referral_grant WHERE actor_uid='local-reviewer'",String.class));
        assertEquals(1,count("trusted_referral_activity"));
    }
    @Test void citizenMissingIdentityAndWrongOrganizationCannotMutate() throws Exception {
        assertEquals(401,call("GET","",null,null,null).statusCode());
        assertEquals(403,call("POST","","local-citizen",create(""),UUID.randomUUID().toString()).statusCode());
        jdbc.update("UPDATE trusted_organization_membership SET organization_id=? WHERE principal_uid='local-staff'",UUID.randomUUID());
        assertEquals(403,call("POST","","local-staff",create(""),UUID.randomUUID().toString()).statusCode());
        assertEquals(0,count("trusted_referral")); assertEquals(0,count("trusted_api_idempotency"));
    }
    @Test void roleMismatchAndUnprovisionedGrantFailClosed() throws Exception {
        String ref=id();
        assertEquals(403,call("POST","/"+ref+"/actions","local-staff","{\"action\":\"START_REVIEW\",\"expectedVersion\":1}",UUID.randomUUID().toString()).statusCode());
        jdbc.update("UPDATE trusted_organization_membership SET operational_role='TEAM' WHERE principal_uid='local-reviewer'");
        assertEquals(403,call("GET","/"+ref,"local-reviewer",null,null).statusCode());
        jdbc.update("UPDATE trusted_referral_grant SET state='REVOKED',provenance=NULL WHERE actor_uid='local-staff'");
        assertEquals(403,call("GET","/"+ref,"local-staff",null,null).statusCode());
        assertEquals(1,count("trusted_referral_activity"));
    }

    @Test void legacyStyleGrantDefaultsRevokedAndActiveGrantRequiresProvenance() throws Exception {
        jdbc.update("DELETE FROM trusted_referral_grant WHERE actor_uid='local-staff'");
        jdbc.update("INSERT INTO trusted_referral_grant (actor_uid,incident_id,organization_id,actor_type) VALUES ('local-staff',?,?,'TEAM')",incident,team);
        assertEquals("REVOKED",jdbc.queryForObject("SELECT state FROM trusted_referral_grant WHERE actor_uid='local-staff'",String.class));
        assertThrows(org.springframework.dao.DataAccessException.class, () ->
                jdbc.update("UPDATE trusted_referral_grant SET state='ACTIVE' WHERE actor_uid='local-staff'"));
        assertEquals(403,call("POST","","local-staff",create(""),UUID.randomUUID().toString()).statusCode());
        assertEquals(0,count("trusted_referral"));
    }
}
