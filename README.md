# Crumple Zone Native v0.2

Experimental directional crash damage for Arma 3 2.18+ using each vehicle’s existing hitpoints and animations.

[Download the mod ZIP](./CrumpleZone_0.2_Native.zip?raw=true) · [Installation and LAN testing guide](./README.txt)

## Quick start

1. Disable Crumple Zone v0.1 and extract the ZIP.
2. In Arma 3 Launcher, select **Mods → Local mod** and choose `@CrumpleZoneNative`.
3. Load the same build on the host, players and headless clients. Try it in Eden before using a copy of an Antistasi campaign.

**Ctrl + Shift + F8** inspects a vehicle. **Ctrl + Shift + F9** scans loaded vehicle classes and writes results to the local RPT log.

## Current limits

The addon is unsigned and has not been tested in-game. Visible damage depends on the model. A door can disappear through an existing animation. This build does not bend arbitrary meshes or spawn detached body parts.

## Development

Run `python checks.py` and `python build.py` from the repository root using Python 3.9 or newer. These checks cover reference calculations, component mappings and package structure. They do not execute SQF.
