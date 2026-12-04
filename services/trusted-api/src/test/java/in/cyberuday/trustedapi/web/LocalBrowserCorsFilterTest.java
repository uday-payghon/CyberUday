package in.cyberuday.trustedapi.web;
import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.*;

class LocalBrowserCorsFilterTest {
    @Test void exactOriginAndBoundedHeadersPermitPreflightWithoutAuthentication() throws Exception {
        var filter=new LocalBrowserCorsFilter("http://127.0.0.1:8898");
        var req=new MockHttpServletRequest("OPTIONS","/api/referrals");
        req.addHeader("Origin","http://127.0.0.1:8898");
        req.addHeader("Access-Control-Request-Method","POST");
        req.addHeader("Access-Control-Request-Headers","authorization,content-type,idempotency-key");
        var res=new MockHttpServletResponse(); filter.doFilter(req,res,new MockFilterChain());
        assertEquals(204,res.getStatus());assertEquals("http://127.0.0.1:8898",res.getHeader("Access-Control-Allow-Origin"));
        assertNull(res.getHeader("Access-Control-Allow-Credentials"));
    }
    @Test void foreignOriginsMissingMethodsAndUnapprovedHeadersDeny() throws Exception {
        for(int kind=0;kind<3;kind++) {
            var req=new MockHttpServletRequest("OPTIONS","/api/referrals");
            req.addHeader("Origin",kind==0?"https://untrusted.invalid":"http://127.0.0.1:8898");
            if(kind!=1)req.addHeader("Access-Control-Request-Method","POST");
            if(kind==2)req.addHeader("Access-Control-Request-Headers","x-role");
            var res=new MockHttpServletResponse();new LocalBrowserCorsFilter("http://127.0.0.1:8898").doFilter(req,res,new MockFilterChain());
            assertEquals(403,res.getStatus());
        }
    }
}
