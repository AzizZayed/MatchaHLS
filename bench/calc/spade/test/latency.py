# Records measured latency per test into build/latency.json (read by
# optimizer/spade_extract.py). exec_cycles = rising edges from start to done;
# load_cycles = host-load cycles (deterministic, one word per cycle);
# avg_ii = exec_cycles / dynamically executed instructions.

import json
import os


def record(design, test, exec_cycles, dyn_instrs, load_cycles):
    path = os.path.join(os.path.dirname(__file__), "..", "build", "latency.json")
    data = {}
    if os.path.exists(path):
        with open(path) as f:
            data = json.load(f)
    data.setdefault(design, {})[test] = {
        "exec_cycles": exec_cycles,
        "dyn_instrs": dyn_instrs,
        "load_cycles": load_cycles,
        "avg_ii": round(exec_cycles / dyn_instrs, 3),
    }
    with open(path, "w") as f:
        json.dump(data, f, indent=1)
