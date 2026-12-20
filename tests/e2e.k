import std;
import math;
import inference_metal from "..";

fn main() {
    let x = [1.0, 2.0, 3.0, 4.0, 5.0];
    let r = inference_metal::dispatch_kernel(x[..], 2.0, 1.0, 4, 1024);
    assert(r.ok && r.threadgroups == 2 && r.dispatched_threads == 8 && abs(r.checksum - 35.0) < 1.0e-12);

    let bad = inference_metal::dispatch_kernel(x[..], 2.0, 1.0, 2048, 0);
    assert(!bad.ok && bad.rc == 2);
    assert(inference_metal::metal_diagnostic(bad.rc) == "threadgroup size (1..1024) or threadgroup memory (>32KB) invalid");

    var empty_x: f64[>..] = [];
    let b1 = inference_metal::dispatch_kernel(empty_x[..], 1.0, 0.0, 4, 0);
    assert(!b1.ok && b1.rc == 1);
    assert(inference_metal::metal_diagnostic(0) == "ok");
    assert(inference_metal::metal_diagnostic(1) == "invalid vector length");
    print("E2E OK");
}
