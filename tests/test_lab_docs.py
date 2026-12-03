from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]

def test_no_hardcoded_temporary_passwords_or_renewal_guarantees():
    docs = "\n".join(path.read_text() for path in ROOT.rglob("*.md"))
    assert "TempPass@2024!" not in docs
    assert "Welcome@2024!" not in docs
    assert "renewal every 90 days" not in docs.lower()
    assert "read-only" in docs.lower()

def test_read_only_inventory_script_uses_only_read_scopes():
    script = (ROOT / "scripts" / "Get-TenantInventory.ps1").read_text()
    assert '"User.Read.All", "Group.Read.All"' in script
    assert "Get-MgUser" in script and "Get-MgGroup" in script
    assert not re.search(r"\b(New-MgUser|Update-MgUser|Remove-MgUser|New-MgGroup|Update-MgGroup|Remove-MgGroup)\b", script)

def test_relative_markdown_links_resolve():
    for markdown in ROOT.rglob("*.md"):
        for target in re.findall(r"\]\(([^)]+)\)", markdown.read_text()):
            if "://" in target or target.startswith("#"):
                continue
            path = target.split("#", 1)[0]
            if path:
                assert (markdown.parent / path).exists(), f"Broken link in {markdown.relative_to(ROOT)}: {target}"
