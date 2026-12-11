"""Load the installed Open WebUI CLI with SINA's version-specific display name."""

import importlib.abc
import importlib.machinery
import sys

MODULE = "open_webui.env"


class DisplayNameLoader(importlib.abc.Loader):
    def __init__(self, upstream):
        self.upstream = upstream

    def create_module(self, spec):
        return self.upstream.create_module(spec)

    def exec_module(self, module):
        self.upstream.exec_module(module)
        module.WEBUI_NAME = "SINA"
        module.WEBUI_FAVICON_URL = "/static/favicon.png"


class DisplayNameFinder(importlib.abc.MetaPathFinder):
    def find_spec(self, fullname, path, target=None):
        if fullname != MODULE:
            return None
        spec = importlib.machinery.PathFinder.find_spec(fullname, path, target)
        if spec is None or spec.loader is None:
            raise ImportError(f"Cannot load {MODULE}")
        spec.loader = DisplayNameLoader(spec.loader)
        return spec


sys.meta_path.insert(0, DisplayNameFinder())

if __name__ == "__main__":
    from open_webui import app

    app()
