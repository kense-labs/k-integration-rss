import std;
import integration_rss from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let docs = ["<rss><item>1</item></rss>", "<feed><entry>1</entry><entry>2</entry></feed>", "<html></html>"];
    let sts = [200, 304, 429, 500];
    for di in 3 {
        for si in 4 {
            let r = integration_rss::fetch_feed(docs[di], sts[si], 30);
            let exp = sts[si] == 304 || (sts[si] == 200 && di < 2);
            let post = if exp {
                r.rc == 0 && r.not_modified == (sts[si] == 304)
            } else if sts[si] == 429 {
                r.rc == 2 && r.retry_after_sec == 30
            } else {
                r.rc != 0 && !r.not_modified
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
