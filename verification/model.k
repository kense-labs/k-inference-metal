import std;
import math;
import inference_metal from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let tgs = [0, 32, 1024, 1025];
    let mems = [0, 32768, 65536];
    let x = [1.0, 2.0, 3.0];
    for ti in 0..4 {
        let tg = tgs[ti];
        for mi in 0..3 {
            let mem = mems[mi];
            let res = inference_metal::dispatch_kernel(x[..], 3.0, 1.0, tg, mem);
            let expected = tg >= 1 && tg <= 1024 && mem <= 32768;
            let post = if expected {
                res.rc == 0 && res.dispatched_threads >= 3 && abs(res.checksum - 21.0) < 1.0e-12
            } else {
                res.rc == 2
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
