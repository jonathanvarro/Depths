"""Area boss probe (#193 follow-up, 2026-11-29): the equipment model against
the bosses the area network added. It reuses equipment_probe.py's item
formulas (stats, strike rules, blows) and simulates simplified pack fights
from data/equipment/area_bosses.json.

    python tools/balance/area_probe.py --seed 1931 --fights 4000

Writes docs/equipment-model/area-probe-report.md. Reads tables only; never
touches saves or live definitions.

The fight model (a lower bound, like the Goblin Queen's): each round the
party takes one action. A draught (10 health) if a front hero is below 30%,
else both front heroes strike: the leader if they can reach it (reach, or
nothing left in the foes' front row), otherwise the weakest foe they can
reach. Back-row foes can be struck only with reach or once their front row
is down (combat_state.can_hit). Every living foe then attacks a random
living front hero. Venomous blows add `venom_per_hit` (venom ticks 1 for 2
turns and refreshes). A coin (`coin`) is the Headsman's/Queen's heavy blow:
a miss or double damage. Summons join every few rounds. No Brace, Flare,
stepping, back-row attacks or prayers: real play has more tools.

The Hollows' own (#320): a foe with `rises` (the Shelfbound) is downed at 1
health the first time a non-blunt blow fells it and comes back up with 40%
on its next turn; a leader with `shield_after_first` (the Flower Knight)
takes half from every blow after the first in a round. The Knight's thrust
at the back row and its bloom (spore sickness, health hidden) aren't
modelled: the thrust lands on a front hero here, which is harsher.
"""

import argparse
import importlib.util
import json
import os
import random
import statistics

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("equipment_probe", os.path.join(HERE, "equipment_probe.py"))
EP = importlib.util.module_from_spec(spec)
spec.loader.exec_module(EP)

AREAS = EP.load("area_bosses.json")
HARDENED, SAVAGE = 1.5, 1  # combat_state HARDENED_HEALTH, SAVAGE_DAMAGE


def foe_numbers(f, floor):
    e = EP.scaled(f["id"], floor)
    hp = e["max_health"]
    lo, hi = e["damage_min"], e["damage_max"]
    marks = f.get("marks", [])
    if "Hardened" in marks:
        hp = EP.roundi(hp * HARDENED)
    if "Savage" in marks:
        lo, hi = lo + SAVAGE, hi + SAVAGE
    if "health_override" in f:  # a proposed retune: base health before marks and floor scaling
        hp = EP.roundi(f["health_override"] * EP.depth_scale().get(floor, 1.0))
    if "damage_override" in f:
        lo, hi = (EP.roundi(v * EP.depth_scale().get(floor, 1.0)) for v in f["damage_override"])
    if f.get("leader"):
        hp = EP.roundi(hp * f.get("leader_health", 1.0))
    return {"name": f.get("name", e["name"]), "hp": hp, "max": hp, "lo": lo, "hi": hi, "accuracy": e["accuracy"],
            "armour": f.get("armour", int(_armour(f["id"]))), "family": f.get("family", ""), "row": f.get("row", "front"),
            "leader": f.get("leader", False), "venom": "Venomous" in marks,
            "rises": f.get("rises", False), "risen": False, "downed": False,
            "shield": f.get("shield_after_first", False), "struck": 0}


def _armour(enemy_id):
    with open(os.path.join(EP.ROOT, "data", "enemies", enemy_id + ".tres"), encoding="utf-8") as fh:
        for line in fh:
            if line.startswith("armour = "):
                return int(line.split("=")[1])
    return 0


def item_of(spec_):
    return EP.fixed(spec_["base"], spec_.get("quality", "ordinary"), spec_.get("growth", "steady"), spec_.get("mods", ()))


def reachable(foes, has_reach):
    living = [f for f in foes if f["hp"] > 0]
    front = [f for f in living if f["row"] == "front"]
    return living if (has_reach or not front) else front


def fight(rng, fdef, loadout):
    model = AREAS["party_model"]
    level = loadout.get("party_level", fdef["party_level"])
    weapon = item_of(loadout["weapon"])
    wl = loadout["weapon"].get("mastery", 0)
    body = item_of(loadout["body"])
    bl = loadout["body"].get("mastery", 0)
    ws, bs = EP.stats(weapon, wl), EP.stats(body, bl)
    base = EP.BASES[weapon["base"]]
    heroes = []
    for h in model["front"]:
        hp = h["health"] + 2 * (level - model["level"]) + bs["health"]
        heroes.append({"hp": hp, "max": hp, "armour": bs["armour"], "hero": h})
    foes = [foe_numbers(f, fdef["floor"]) for f in fdef["foes"]]
    summon = fdef.get("summon")
    called = 0
    draughts = model["draughts"]
    for rnd in range(1, 100):
        for f in foes:
            f["struck"] = 0
        low = [h for h in heroes if 0 < h["hp"] < h["max"] * 0.3]
        if low and draughts > 0:
            draughts -= 1
            low[0]["hp"] = min(low[0]["max"], low[0]["hp"] + 10)
        else:
            for h in heroes:
                if h["hp"] <= 0:
                    continue
                targets = reachable(foes, base.get("reach", False))
                if not targets:
                    break
                leader = [f for f in targets if f["leader"]]
                target = leader[0] if leader and len(targets) == 1 else min((f for f in targets if not f["leader"]), key=lambda f: f["hp"], default=leader[0] if leader else targets[0])
                if loadout.get("focus_leader") and leader:
                    target = leader[0]
                hero = h["hero"]
                if rng.random() < EP.hit_chance(hero["accuracy"], ws["accuracy"]):
                    strength = hero["strength_bonus"] if (base["force"] or (base["light"] and hero["strength_bonus"] > 0)) else 0
                    dmg = EP.blow(rng.randint(ws["damage"][0], ws["damage"][1]), ws, base, target, True, strength)
                    if target["shield"] and target["struck"] > 0:
                        dmg = max(1, dmg // 2)
                    target["struck"] += 1
                    target["hp"] -= dmg
                    if target["rises"] and target["hp"] <= 0 and not target["risen"] and not target["downed"] and base["strike"] != "smash":
                        target["hp"], target["downed"], target["risen"] = 1, True, True
        if not any(f["hp"] > 0 and f["leader"] for f in foes):
            return True, rnd, sum(max(0, h["hp"]) for h in heroes) / sum(h["max"] for h in heroes)
        if summon and rnd % summon["every_rounds"] == 0 and called < summon["max"]:
            called += 1
            foes.append(foe_numbers({"id": summon["id"], "row": "front", "family": "beast"}, fdef["floor"]))
        for f in foes:
            living = [h for h in heroes if h["hp"] > 0]
            if not living:
                break
            if f["hp"] <= 0:
                continue
            if f["downed"]:
                f["downed"] = False
                f["hp"] = -(-f["max"] * 2 // 5)  # its cords drag it up with 40%
                continue
            h = rng.choice(living)
            if rng.random() < f["accuracy"]:
                dmg = rng.randint(f["lo"], f["hi"])
                if f["leader"] and fdef.get("coin") and rng.random() < fdef["coin"]:
                    dmg = 0 if rng.random() < 0.5 else dmg * 2
                if dmg:
                    h["hp"] -= max(1, dmg - h["armour"]) + (fdef.get("venom_per_hit", 0) if f["venom"] else 0)
        if all(h["hp"] <= 0 for h in heroes):
            return False, rnd, 0.0
    return False, 100, 0.0


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--seed", type=int, default=1931)
    ap.add_argument("--fights", type=int, default=4000)
    args = ap.parse_args()
    rng = random.Random(args.seed)
    lines = ["# Area boss probe (#193 follow-up)", "",
             "Generated by `python tools/balance/area_probe.py --seed %d --fights %d`, from `data/equipment/area_bosses.json` "
             "and the live item tables. Monster numbers from `data/enemies/*.tres`, scaled by floor. "
             "**A simplified model and a lower bound:** see the script's notes." % (args.seed, args.fights), ""]
    summary = {}
    for fdef in AREAS["fights"]:
        foes = [foe_numbers(f, fdef["floor"]) for f in fdef["foes"]]
        lines += ["## %s" % fdef["name"], "",
                  "Floor %d, gear region %d, party level %d. Foes: %s.%s" % (
                      fdef["floor"], fdef["gear_region"], fdef["party_level"],
                      "; ".join("%s %d health, %d–%d, armour %d%s%s" % (f["name"], f["hp"], f["lo"], f["hi"], f["armour"], ", back row" if f["row"] == "back" else "", ", venomous" if f["venom"] else "") for f in foes),
                      (" Summons a %s every %d rounds (up to %d)." % (fdef["summon"]["id"].replace("_", " "), fdef["summon"]["every_rounds"], fdef["summon"]["max"])) if fdef.get("summon") else ""), "",
                  "| Loadout (both front heroes) | Wins | Rounds (median) | Health left (median, wins) |", "|---|---|---|---|"]
        summary[fdef["id"]] = []
        for lo in fdef["loadouts"]:
            results = [fight(rng, fdef, lo) for _ in range(args.fights)]
            wins = [r for r in results if r[0]]
            rate = len(wins) / len(results)
            summary[fdef["id"]].append((lo["name"], rate))
            lines.append("| %s | %.0f%% | %s | %s |" % (lo["name"], 100 * rate,
                         ("%d" % statistics.median(r[1] for r in wins)) if wins else "–",
                         ("%.0f%%" % (100 * statistics.median(r[2] for r in wins))) if wins else "–"))
        lines.append("")
    out = os.path.join(EP.MODEL, "area-probe-report.md")
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
    for k, rows in summary.items():
        print(k + ": " + ", ".join("%s %.0f%%" % (n.split(" (")[0], 100 * r) for n, r in rows))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
