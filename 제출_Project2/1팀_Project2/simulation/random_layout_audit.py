from collections import Counter
import random

import cargo_test as c

SEED = 20261207
COUNT = 24
poses = {
    q: [(rec, frozenset(rec["cells"])) for rec in c.recs(q)]
    for q in range(c.NP)
}
rays = {
    cells: frozenset((row, x) for row, col in cells for x in range(col, 5))
    for alternatives in poses.values() for _, cells in alternatives
}
cells_for = {id(rec): cells for alternatives in poses.values() for rec, cells in alternatives}


def occupied(layout):
    return frozenset().union(*(cells_for[id(rec)] for rec in layout.values()))


def path_free(rec, layout):
    return not rays[cells_for[id(rec)]] & occupied(layout)


def delivery_possible(layout, order):
    layout = dict(layout)
    for package in order:
        if not path_free(layout.pop(package), layout):
            return False
    return True


def allowed_recommendations(layout, order):
    for rec, _ in poses[c.P]:
        if path_free(rec, layout) and delivery_possible({**layout, c.P: rec}, order):
            return 0, [(rec, None, None)]
    alternatives = []
    best_dist = None
    for q, old in layout.items():
        rest = {p: rec for p, rec in layout.items() if p != q}
        if not path_free(old, rest):
            continue
        for new, _ in poses[q]:
            if new is old or not path_free(new, rest):
                continue
            distance = abs(old["r"] - new["r"]) + abs(old["c"] - new["c"])
            if best_dist is not None and distance > best_dist:
                continue
            moved = {**rest, q: new}
            for rec, _ in poses[c.P]:
                if path_free(rec, moved) and delivery_possible({**moved, c.P: rec}, order):
                    if best_dist is None or distance < best_dist:
                        alternatives.clear()
                        best_dist = distance
                    alternatives.append((rec, q, new))
    return (1, alternatives) if alternatives else (2, [])


def place_from_door(order, rnd):
    layout = {}
    for p in reversed(order):
        free = [rec for rec, _ in poses[p] if path_free(rec, layout)]
        if not free:
            return None
        layout[p] = rnd.choice(free)
    assert delivery_possible(layout, order)
    return layout


def handoff(w, q):
    w.on.pop(q)
    w.pad.append(q)
    assert w.tick()["P"][q] == "H"
    data = w.tick(1, key1=True)
    assert f"D{c.NAMES[q]}" in data["E"]
    w.pad.remove(q)
    return data


def exercise(order, layout, k, drop, expected_type, choices):
    final = order[:drop] + [c.P] + order[drop:]
    w = c.World()
    c.inject(w, "".join(c.NAMES[q] for q in order), drop, 1, k)
    w.on = dict(layout)
    w.tick()
    assert "G" in w.tick(1, key2=True)["E"]
    for q in order[:k]:
        last = handoff(w, q)
    assert last["S"][0] == "Q"
    w.pad.append(c.P)
    data = w.tick()
    assert data["O"] == "".join(c.NAMES[q] for q in final)
    if expected_type == 2:
        assert data["S"][0] == "L" and "AP" in data["E"], data
        done = [int(q in order[:k]) for q in range(c.NP)]
        c.reload_all(w, data, done, "[seeded audit]")
        assert w.frames[-1][3].find("EF\n") >= 0
        return
    for rec, q, new in choices:
        plans = [(c.NAMES[c.P], rec)]
        if q is not None:
            plans.append((c.NAMES[q].lower(), new))
        if data["R"] == c.grid(plans) + str(expected_type):
            break
    else:
        raise AssertionError(f"Expected a type {expected_type} valid recommendation, got {data['R']}")
    c.move_then_place(w, c.P, rec, q, new)
    assert "LP" in w.tick()["E"]
    for q in final[k:]:
        data = handoff(w, q)
    assert "F" in data["E"] and data["S"][2:4] == "55"
    assert not c.fails, c.fails


def main():
    rnd = random.Random(SEED)
    results = Counter()
    seen = set()
    for _ in range(500):
        order = rnd.sample(list(range(4)), 4)
        layout = place_from_door(order, rnd)
        if layout is None:
            continue
        k = rnd.randint(1, 3)
        drop = rnd.randint(k, 4)
        signature = (tuple(order), k, drop, tuple((p, id(layout[p])) for p in sorted(layout)))
        if signature in seen:
            continue
        seen.add(signature)
        final = order[:drop] + [c.P] + order[drop:]
        remaining = {p: rec for p, rec in layout.items() if p not in order[:k]}
        outcome, choices = allowed_recommendations(remaining, final[k:])
        assert not c.fails
        exercise(order, layout, k, drop, outcome, choices)
        assert not c.fails, c.fails
        results[outcome] += 1
        if sum(results.values()) == COUNT:
            break
    assert sum(results.values()) == COUNT
    assert [results[i] for i in range(3)] == [13, 7, 4], results
    print(f"무작위 배치: {COUNT}/{COUNT} 완료 (시드 {SEED}, 이동 없음 {results[0]}, 한 개 이동 {results[1]}, 전체 재적재 {results[2]})")
    

if __name__ == "__main__":
    main()
