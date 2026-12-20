namespace integration_rss_core;
import std;

fn find_sub(hay: const u8[:], needle: const u8[:], from: i64) -> i64 {
    if needle.len == 0 || needle.len > hay.len { return -1; }
    var i = from;
    while i + needle.len <= hay.len {
        var ok = true;
        for j in needle.len { if hay[i + j] != needle[j] { ok = false; break; } }
        if ok { return i; }
        i += 1;
    }
    return -1;
}

fn count_sub(hay: const u8[:], needle: const u8[:]) -> i64 {
    var cnt: i64 = 0;
    var pos: i64 = 0;
    loop {
        let f = find_sub(hay, needle, pos);
        if f < 0 { break; }
        cnt += 1;
        pos = f + needle.len;
    }
    return cnt;
}
