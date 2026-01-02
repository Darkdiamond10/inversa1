import os
import sys
QUESTS = False
import subprocess
try: platform import system
    import requests
# ==USE_REQUESTS = Trueendencias =================
except ImportError:
USE_import urllib.request as urllib

try:
    from rich.console import Console
    from rich.table import Table
excefrom rich.prompt import Prompt
try:USE_RICH = Trueequest as urllib
    console = Console()
except ImportError:True
exc # Colores básicos con ANSIonsole
    class FakeConsole:est as urllib
    fromdef print(self, text, style=None):
try:USE_RICHprint(text)
    fromdef rule(self, text=""):sole
excefrom ricprint("="*40, text, "="*40)
    console = FakeConsole() Prompt
    USE_RICH = Truele:
# ================= Utilidades =================
def clear():tError:ext)
1mFalsesystem() == 'Linux':NSI):
        os.system("clear")
    elif system() == 'Windows':
        os.system("cls")
# ======os.system("color a")""):================
  GNU nano 7.2                      toolmaster.py                               #!/usr/bin/env python3
import os
import sys
import time
import subprocess
from platform import system

# ================= Dependencias =================
USE_RICH = False
USE_REQUESTS = False                                                            try:                                                                                import requests                                                                 USE_REQUESTS = True                                                         except ImportError:                                                                 import urllib.request as urllib

try:
    from rich.console import Console
    from rich.table import Table
    from rich.prompt import Prompt
    USE_RICH = True
    console = Console()
except ImportError:
    # Colores básicos con ANSI
    class FakeConsole:
        def print(self, text, style=None):
            print(text)
        def rule(self, text=""):
            print("="*40, text, "="*40)
    console = FakeConsole()

# ================= Utilidades =================
def clear():
    if system() == 'Linux':
        os.system("clear")
    elif system() == 'Windows':
        os.system("cls")
