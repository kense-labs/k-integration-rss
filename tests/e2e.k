import std;
import integration_rss from "..";

fn main() {
    // 01: RSS 2.0, Atom, and 304 Not Modified
    let r1 = integration_rss::fetch_feed("<rss><channel><item>a</item><item>b</item></channel></rss>", 200, 0);
    assert(r1.ok && r1.format == 1 && r1.items == 2 && !r1.not_modified);
    let r2 = integration_rss::fetch_feed("<feed><entry>x</entry></feed>", 200, 0);
    assert(r2.ok && r2.format == 2 && r2.items == 1);
    let r3 = integration_rss::fetch_feed("", 304, 0);
    assert(r3.ok && r3.not_modified && r3.items == 0);

    // 02: diagnostics for 429 rate limit, malformed feed, 500 error
    let e1 = integration_rss::fetch_feed("", 429, 120);
    assert(!e1.ok && e1.rc == 2 && e1.retry_after_sec == 120 && integration_rss::rss_diagnostic(e1.rc) == "feed_rate_limited_429");
    let e2 = integration_rss::fetch_feed("<html>not a feed</html>", 200, 0);
    assert(!e2.ok && e2.rc == 1 && integration_rss::rss_diagnostic(e2.rc) == "malformed_rss_or_atom_xml");
    let e3 = integration_rss::fetch_feed("", 500, 0);
    assert(!e3.ok && e3.rc == 3 && integration_rss::rss_diagnostic(e3.rc) == "feed_http_error");

    // 03: empty RSS feed with 0 items is valid
    let r0 = integration_rss::fetch_feed("<rss><channel></channel></rss>", 200, 0);
    assert(r0.ok && r0.format == 1 && r0.items == 0);
    // diagnostic coverage
    assert(integration_rss::rss_diagnostic(0) == "ok");
    assert(integration_rss::rss_diagnostic(1) == "malformed_rss_or_atom_xml");
    assert(integration_rss::rss_diagnostic(2) == "feed_rate_limited_429");
    assert(integration_rss::rss_diagnostic(3) == "feed_http_error");
    assert(integration_rss::rss_diagnostic(99) == "unknown_rss_error");
    assert(integration_rss::rss_diagnostic(-1) == "unknown_rss_error");
    print("E2E OK");
}
