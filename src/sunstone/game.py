"""Core game class: owns the window, the main loop, and top-level state."""

from __future__ import annotations

import math

import pygame

from . import settings


class Game:
    """Sets up the display and runs the fixed-timestep-ish main loop."""

    def __init__(self) -> None:
        pygame.init()
        self.screen = pygame.display.set_mode(
            (settings.SCREEN_WIDTH, settings.SCREEN_HEIGHT)
        )
        pygame.display.set_caption(settings.TITLE)
        self.clock = pygame.time.Clock()
        self.running = False
        self.elapsed = 0.0  # seconds since start, for simple animation

    def run(self) -> None:
        """Start the main loop. Blocks until the window is closed."""
        self.running = True
        while self.running:
            # dt in seconds; also caps the framerate at settings.FPS
            dt = self.clock.tick(settings.FPS) / 1000.0
            self.elapsed += dt
            self._handle_events()
            self._update(dt)
            self._draw()
        pygame.quit()

    def _handle_events(self) -> None:
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                self.running = False
            elif event.type == pygame.KEYDOWN and event.key == pygame.K_ESCAPE:
                self.running = False

    def _update(self, dt: float) -> None:
        # Game state updates go here. Placeholder for now.
        pass

    def _draw(self) -> None:
        self.screen.fill(settings.BACKDROP)

        # A gently pulsing "sunstone" so you can see the loop is alive.
        pulse = (math.sin(self.elapsed * 2.0) + 1) / 2  # 0..1
        radius = 60 + pulse * 20
        center = (settings.SCREEN_WIDTH // 2, settings.SCREEN_HEIGHT // 2)
        pygame.draw.circle(self.screen, settings.SUN_DEEP, center, int(radius + 12))
        pygame.draw.circle(self.screen, settings.SUN_AMBER, center, int(radius))

        pygame.display.flip()
