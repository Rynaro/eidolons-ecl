"""The four wire aliases. Roles and CLI shortcuts are not actor IDs."""

CURRENT = {"atlas": "locke", "idg": "orran", "forge": "ignis", "vigil": "nashu"}
LEGACY = {new: old for old, new in CURRENT.items()}


def wire_id(name: str, *, canonical_ids: bool) -> str:
    return (CURRENT if canonical_ids else LEGACY).get(name, name)
