"""Use fresh icon URLs when a proxy still caches the upstream static assets."""

from pathlib import Path
import re
import sys

page = Path(sys.argv[1])
html = page.read_text()
marker = '<link rel="stylesheet" href="/static/custom.css" crossorigin="use-credentials" />'
if html.count(marker) != 1 or 'data-sina-icon-cache' in html:
    raise SystemExit("Unexpected SINA frontend entry page")
html = re.sub(
    r"/static/(favicon(?:-96x96)?\.(?:png|svg|ico)|splash(?:-dark)?\.png)",
    r"/static/\1?sina=d54413e84dc0",
    html,
)
style = """
<style data-sina-icon-cache>
  #auth-page img[src$="/static/favicon.png"],
  img.sidebar-new-chat-icon[src$="/static/favicon.png"],
  #sidebar img[src$="/static/favicon.png"] {
    content: url("/static/favicon.png?sina=d54413e84dc0");
  }
  #auth-login-card::before, #sidebar-webui-name::after { content: none; }
</style>"""
html = html.replace(marker, marker + style)
staged = page.with_name(".sina-entry-stage")
staged.write_text(html)
staged.chmod(page.stat().st_mode & 0o777)
staged.replace(page)
