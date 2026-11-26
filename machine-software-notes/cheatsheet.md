# Cheat Sheet

## Machine Expert – Basic: keyboard shortcuts (ladder editor)
| Shortcut | Action |
|----------|--------|
| F5 / Shift+F5 | NO contact / NC contact |
| F6 / Shift+F6 | Open / closed branch |
| Ctrl+Shift+F4 / F5 | Rising / falling edge contact |
| F7 / Ctrl+F7 | Coil / inverse coil |
| Ctrl+F5 / Ctrl+F6 | Set coil / Reset coil |
| F8 | Application instruction |
| F9 / F10 | Draw horizontal / vertical line |
| Ctrl+F9 / Ctrl+F10 | Delete horizontal / vertical line |
| Ctrl+B / Ctrl+W | Start / stop simulator |
| Ctrl+mouse wheel | Zoom |
| F1 | Help |

## Procedure: from zero to a running program (Basic)
1. Start menu → **Nouveau projet**
2. **Configuration**: pick the exact controller reference, add expansion modules, configure I/O
3. **Programmation** → define **symbols** for I/O first (Outils > Objets d'E/S)
4. Write networks in the master task POU
5. Check status bar: **"Aucune erreur"**
6. **Mise en service** → Lancer le simulateur (Ctrl+B) *or* Connecter to the real PLC
7. **PC vers contrôleur (chargement)** → **Exécuter contrôleur**
8. Debug with an **animation table**; force inputs if needed
9. Save (.smbp)

## Procedure: create a Grafcet (SFC)
1. Master task → add a Grafcet POU
2. Double-click cells to add steps; first one = initial (double border)
3. Drag from bottom of a step to the next one → transition
4. Double-click step → add network(s) with actions (LD/IL)
5. Program each transition (one boolean network)
6. Outputs: preferably drive coils from `%Xi` in a POU after the Grafcet (write each output once!)

## Troubleshooting quick list
- Can't go to RUN → physical switch on STOP? Run/Stop input at 0?
- Transfer button greyed → hardware config mismatch, password, or apps already identical
- "Niveaux fonctionnels non compatibles" → update firmware or lower functional level
- ETH LED 3 flashes → no cable; 4 → duplicate IP; 6 → invalid IP
- Value field red in animation table → object doesn't exist in config
- Simulator won't start → compilation error
