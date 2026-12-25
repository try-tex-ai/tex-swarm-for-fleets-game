"""Says whose agents are in the state that this folder's Terraform uses."""

import json
from pathlib import Path


def names(state):
    held = json.loads(state.read_text() or "{}") if state.exists() else {}
    return [i["attributes"]["name"] for r in held.get("resources", []) if r["type"] == "tex_agent" for i in r["instances"]]


def build(state):
    """The build whose agents these are, or "" for no agents. A build's name is one
    word before each agent's, and the first build has none."""
    first = [n.split("-")[0] for n in names(state)]
    plain = {"captain", "engine", "ship", "graphics", "art", "reviewer"}
    return "" if not first else "claude" if plain & {*first} else first[0]


if __name__ == "__main__":
    backend = json.loads(Path(".terraform/terraform.tfstate").read_text())["backend"]["config"]
    # An empty state is this folder's from now on, and the state keeps that.
    print(json.dumps({"build": build(Path(backend["path"] or "terraform.tfstate")) or Path.cwd().name}))
