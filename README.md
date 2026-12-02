# SAP ABAP Inventory Management Report
Native ABAP source kit for inventory visibility, low-stock thresholds, material/warehouse filters and estimated inventory valuation. **Source prepared only; no SAP system activation or execution has been performed.** Do not describe this as a completed SAP deployment until you have successfully run it in your own development system.

## Choose the right edition
- **Cloud (recommended for SAP BTP ABAP environment):** custom demo stock table, ABAP SQL, ADT console output and ABAP Unit tests. No direct access to unreleased standard tables; no classic ALV claim. This is the intended trial path.
- **Classic (optional):** separate Standard ABAP report using MARA/MARD, MBEW, plant and company-code data, and SALV output. Requires a compatible, authorized SAP development system. Stock valuation is an estimate based on unrestricted stock, price control and price unit; it is not an FI valuation report. Split valuation, special stock, currencies and authorizations require customer-system-specific validation. Do not execute it against real inventory without authorization.

## Cloud setup in Eclipse ADT
1. Follow [Create an ABAP Cloud Project](https://developers.sap.com/tutorials/abap-environment-create-abap-cloud-project). Obtain a trial or licensed development user yourself; trial availability can vary.
2. Create a local package or permitted development package. Create database table `ZTEX_INV_STOCK` and paste `src/cloud/ztex_inv_stock.ddl`. Activate it. If the system requires a namespace suffix, rename all matching identifiers consistently.
3. Create classes `ZCL_TEX_INV_SEED` and `ZCL_TEX_INV_REPORT`, paste the matching `.abap` sources and activate.
4. Paste `zcl_tex_inv_report.testclasses.abap` in the report class's **Local Test Classes** tab. Activate and run ABAP Unit from ADT.
5. Run the seed class as ABAP Application (Console), then run the report class the same way. The seed only modifies four named synthetic rows.
6. Edit the console method's filter variables (`material`, `warehouse`, `low_only`), activate and rerun. Alternatively call `get_inventory` with optional inputs from another class. Capture genuine ADT output and ABAP Unit results in `docs/VALIDATION.md`.

## Expected synthetic results (not measured)
| Material | Warehouse | Stock | Reorder | Unit cost INR | Value INR | Status |
|---|---|---:|---:|---:|---:|---|
| FABRIC-COTTON | W001 | 120 kg | 200 | 250 | 30,000 | LOW STOCK |
| FABRIC-COTTON | W002 | 300 kg | 200 | 250 | 75,000 | OK |
| THREAD | W001 | 1,000 m | 500 | 0.10 | 100 | OK |
| TSHIRT | W001 | 45 pc | 50 | 180 | 8,100 | LOW STOCK |

Valuation = quantity × unit cost (same row currency). Low stock means stock strictly below the reorder threshold. Empty filters mean all matching records. Do not sum quantities across units or valuations across currencies.

Official references: [SAP ABAP Cloud language restrictions](https://help.sap.com/docs/abap-cloud/abap-cloud/abap-language), [Create your first console application](https://developers.sap.com/tutorials/abap-environment-console-application/). The optional classic report is not intended for ABAP Cloud.
