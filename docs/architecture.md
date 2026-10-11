# Constellation — Software Architecture

## 1. Overview

Constellation is a Flutter-based Android application for local network monitoring, connected-device discovery, and router management where supported by the user's router.

## 2. Architectural approach

The application follows a feature-based, layered architecture. Features are separated by responsibility, while presentation, application logic, and data or platform integration remain distinct.

## 3. Main layers

- **Presentation:** Screens, reusable widgets, navigation, and user interaction.
- **Application:** Coordinates use cases such as discovering devices, running connectivity tests, and managing device labels.
- **Data and integration:** Implements network discovery, local persistence, Android platform interactions, and router-specific communication.

## 4. Feature modules

- Dashboard: Network overview and key measurements.
- Devices: Discovered devices, labels, and device history.
- Network: Connectivity details and local network information.
- Monitoring: Latency measurements, history, and performance graphs.
- Router: Router information and supported management operations.
- Settings: Application preferences and configuration.

## 5. Design principles

- Keep the user interface independent of networking and router implementations.
- Use separate router adapters for supported router models or protocols.
- Handle missing permissions, unsupported features, and network errors gracefully.
- Do not assume that every router exposes management capabilities.
- Keep credentials and other sensitive configuration out of source control.

## 6. Testing

Test application logic independently, widget behavior with Flutter widget tests, and network or router integrations with controlled test cases where practical.