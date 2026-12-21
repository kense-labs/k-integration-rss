namespace integration_rss;
import std;
import .internal.integration_rss_core;

// Format: 0=none(304), 1=RSS2, 2=Atom
struct FeedResult {
    ok:              bool = false,
    rc:              i64  = 0,
    format:          i64  = 0,
    items:           i64  = 0,
    not_modified:    bool = false,
    retry_after_sec: i64  = 0,
}

inline fn rss_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_rss_or_atom_xml"; }
    if rc == 2 { return "feed_rate_limited_429"; }
    if rc == 3 { return "feed_http_error"; }
    return "unknown_rss_error";
}

inline fn fetch_feed(xml: const u8[:], http_status: i64, retry_after: i64) -> FeedResult {
    if http_status == 429 {
        let w = if retry_after > 0 { retry_after } else { 1 };
        return FeedResult { ok: false, rc: 2, retry_after_sec: w, .. };
    }
    if http_status == 304 {
        return FeedResult { ok: true, rc: 0, format: 0, items: 0, not_modified: true, retry_after_sec: 0 };
    }
    if http_status != 200 {
        return FeedResult { ok: false, rc: 3, .. };
    }
    if integration_rss_core::find_sub(xml, "<rss", 0) >= 0 && integration_rss_core::find_sub(xml, "</rss>", 0) >= 0 {
        let n = integration_rss_core::count_sub(xml, "<item>");
        return FeedResult { ok: true, rc: 0, format: 1, items: n, not_modified: false, retry_after_sec: 0 };
    }
    if integration_rss_core::find_sub(xml, "<feed", 0) >= 0 && integration_rss_core::find_sub(xml, "</feed>", 0) >= 0 {
        let n = integration_rss_core::count_sub(xml, "<entry>");
        return FeedResult { ok: true, rc: 0, format: 2, items: n, not_modified: false, retry_after_sec: 0 };
    }
    return FeedResult { ok: false, rc: 1, .. };
}
