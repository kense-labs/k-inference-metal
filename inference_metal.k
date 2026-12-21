namespace inference_metal;

import std;
import .internal.inference_metal_core;

struct DispatchReport {
    ok:                 bool = false,
    rc:                 i64  = 0,
    threadgroups:       i64  = 0,
    dispatched_threads: i64  = 0,
    checksum:           f64  = 0.0,
}

inline fn metal_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid vector length"; }
    return "threadgroup size (1..1024) or threadgroup memory (>32KB) invalid";
}

// Dispatches y[i] = alpha * x[i] + beta across threadgroups
inline fn dispatch_kernel(x: const f64[:], alpha: f64, beta: f64, tg_size: i64, shared_bytes: i64) -> DispatchReport {
    let n = x.len;
    if n < 1 {
        return DispatchReport { ok: false, rc: 1, .. };
    }
    if tg_size < 1 || tg_size > 1024 || shared_bytes < 0 || shared_bytes > 32768 {
        return DispatchReport { ok: false, rc: 2, .. };
    }
    let groups = inference_metal_core::ceil_div(n, tg_size);
    var acc = 0.0;
    for g in 0..groups {
        for tid in 0..tg_size {
            let idx = g * tg_size + tid;
            if idx >= 0 && idx < n { acc += alpha * x[idx] + beta; }
        }
    }
    return DispatchReport {
        ok:                 true,
        rc:                 0,
        threadgroups:       groups,
        dispatched_threads: groups * tg_size,
        checksum:           acc,
    };
}
