# Engineering Safety, Data Privacy & Advisory-Only Policy

---

## 1. Electrical & Physical Safety

- **Extra-Low Voltage Operation:** All field electronics (Raspberry Pi 4, ESP32, capacitive soil probes, Hall-effect flow sensor, ambient sensor) operate strictly at **3.3V–5V DC**.
- **Water & Environmental Isolation:** Computing electronics are housed inside a 3D-printed **CAD v004** weather-shielded enclosure (tree/post mounted with V-saddle and webbing strap), physically isolated from irrigation water lines.
- **Workshop Safety:** Soldering and 3D printing (PLA/PETG) are performed solely in the ventilated school electronics lab under Adult Sponsor / Qualified Scientist supervision with safety goggles and lead-free solder.
- **No Hazardous Materials:** Zero pesticides, zero hazardous chemicals, zero high-voltage AC circuits (>24V), and zero cultured plant pathogens are handled or stored by the system.

---

## 2. Strict Advisory-Only Policy

FarmLens is designed strictly as a **decision-support and record-keeping tool**—never an autonomous agricultural actuator:
- It **never** triggers automated pesticide spraying.
- It **never** autonomously opens or closes irrigation valves in Phase 1 or Phase 2.
- It **never** substitutes for a certified agronomist or laboratory assay when symptoms are ambiguous or disputed; instead, it bundles an **Offline Expert Review Packet** (original frames, aligned temporal views, sensor history, and water ledger).
- The farmer always retains full decision authority.

---

## 3. Data Privacy & Repository Governance

- **Zero PII in Git:** Real farmer identities, faces, contact information, national IDs, precise sensitive farm coordinates, credentials, and private field records must never be committed to Git or uploaded to public cloud services.
- **Pseudonymous Manifests:** Shareable manifests use pseudonymous IDs (`plant_id`, `plot_id`, `session_id`); raw field datasets remain in a permission-controlled local store with encrypted backups.
- **Local Security Controls:** The field node enforces paired access, device credentials, schema validation, network restriction, and setting-change logs, with secrets kept out of screenshots, source code, and exported reports.

---

## 4. Institutional Alignment & Attribution Rules

- **Egypt Vision 2030:** Referenced strictly as the national sustainability and agricultural modernization context guiding our resource-accountability design. No official governmental certification or endorsement is claimed.
- **Acknowledgements:** Supervision and fabrication/testing support acknowledged for **Dr. Hany Soliman El-Sayed Elnashar** (Head of AI Program, Egypt-Japan KOSEN) and the **EJ-KOSEN Electronics & Fabrication Lab**. No external person or institution is listed as endorsing field results without written permission.
