"""Entry point for Sunstone. Run with: python main.py"""

import sys
from pathlib import Path

# Make the `src` layout importable without an install step.
sys.path.insert(0, str(Path(__file__).parent / "src"))

from sunstone.game import Game  # noqa: E402


def main() -> None:
    Game().run()


if __name__ == "__main__":
    main()
