# SAP reference — Localisation

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 6

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Change Nota Fiscal | TR | J1B2N |
| Create Nota Fiscal | TR | J1B1N |
| Define Tax Calculation Settings | TR | J1BTAX |
| Display Nota Fiscal | SAPUI5 | glo.log.br.verifynotafiscal |
| Monitor NF-e | TR | J1BNFE |
| Schedule Follow-On Document Processing | FAIL |  |

## Data models behind the Fiori apps

### Display Nota Fiscal — `C_BR_VERIFYNOTAFISCAL_CDS`

- **C_BR_VerifyNotaFiscal**: Document Number, Issuer Name, Issuer Type, Nota Fiscal Issuer CNPJ/CPF, State Tax Number, Municipal Tax Number, State Tax Number (ST), Nota Fiscal Issuer CNAE, Issuer CRT, Street and House Number, District, Postal Code, Nota Fiscal City / Region, Telephone Number, Receiver Name, Receiver Type, Receiver CNPJ, Receiver CNAE, Receiver CRT, Receiver Foreign Identification, Invoice Number, Invoice Net Amount, Invoice Original Amount, Invoice Discount Amount, ICMS Base, ICMS Amount, ICMS ST Base Amount, ICMS ST Amount, ICMS Origin, ICMS Destination, ICMS FCP Base, ICMS FCP Amount, ICMS ST FCP Base, ICMS ST FCP Amount, IPI Amount, Freight Amount, Insurance Amount, Other Expenses Amount, Total Product Amount, Net Discount Amount, Nota Fiscal Total Amount, Exempt ICMS Amount, Name, Street, City, Region, Transporter CPF / CNPJ, Freight Mode, License Plate, Cargo Carrier ID, Nota Fiscal Type, Access Key, Business Place, Movement Direction, Operation Type, Reference Document, Follow-On Document, Document Date, Posting Date, Number for Non-Electronic Documents, Protocol Number, Document Status, Nota Fiscal Model, BR_NFTitle, Electronic Fiscal Document, Service NF/NF-e, Year, Document Month, Access Key CNPJ/CPF, Nota Fiscal Series
