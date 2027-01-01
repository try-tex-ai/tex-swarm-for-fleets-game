"""Says whose agents are in the state that this folder's Terraform uses."""

import json
from pathlib import Path


def agents(state):
    """Each agent the state holds, as Terraform keeps it."""
    held = json.loads(state.read_text() or "{}") if state.exists() else {}
    return [i["attributes"] for r in held.get("resources", []) if r["type"] == "tex_agent" for i in r["instances"]]


def ids(state):
    """What Tex calls each agent: its project's id and its name."""
    return [a["id"] for a in agents(state)]


def build(state):
    """The build whose agents these are, or "" for no agents. A build's project is
    fleets- and its name. Agents in no project are from before each build had one."""
    its = {(a.get("project") or "General").removeprefix("fleets-") for a in agents(state)}
    return " and ".join(sorted(its))


if __name__ == "__main__":
    backend = json.loads(Path(".terraform/terraform.tfstate").read_text())["backend"]["config"]
    # An empty state is this folder's from now on, and the state keeps that.
    print(json.dumps({"build": build(Path(backend["path"] or "terraform.tfstate")) or Path.cwd().name}))
