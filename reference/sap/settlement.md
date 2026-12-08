# SAP reference — Settlement

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 5

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Manage Freight Cost Allocation Documents | SAPUI5 | ci.settleman.fcadoc.manages1 |
| Manage Workflows for Condition Contracts | SAPUI5 | io.bpm.sworkfloweditor |
| Manage Workflows for Personnel Settlement Documents | SAPUI5 | io.bpm.sworkfloweditor |
| Manage Workflows for Settlement Documents | SAPUI5 | io.bpm.sworkfloweditor |
| Monitor Freight Cost Allocation Document Items | SAPUI5 | ci.settleman.fcadoc.itm.monitors1 |

## Data models behind the Fiori apps

### Manage Workflows for Condition Contracts — `SWF_FLEX_DEF_SRV`

- **WorkflowTemplate**: Application Object ID, Scenario ID, Is Draft Entity, Scenario Version, File format version of XML resource, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **WorkflowOrder**: Scenario Id, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **AdhocWorkflow**: Application Object ID, Scenario ID, Is Draft Entity, Scenario Version, File format version of XML resource, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **WorkflowInstance**: Workflow Instance ID, Scenario ID, Scenario Version, File format version of XML resource, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **Scenario**: Scenario ID, Subject, Description, Application Component, Creation SAP Release, Creation Time Stamp, Last Change SAP Release, Last Change Time Stamp, Content Development Allowed, Content Development Disallowed Reason
- **ScenarioVersion**: Scenario ID, Scenario Version, File format version of XML resource, Mime Type of Resource, Application Component, Creation SAP Release, Creation Time Stamp, Last Change SAP Release, Last Change Time Stamp
- **Workflow**: Process Definition ID, Scenario ID, Scenario Version, Subject, File format version of XML resource, Mime Type, Validity Start Time Stamp, Validity End Time Stamp, Status, Is Predelivered, Is Read Only, Language (ISO), Longtext Original Language, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name, Order Number
- **ExtensionWorkflowDefinition**: Scenario, ID, Name, Version, Created by, Created at
- *Actions:* CreateWorkflowTemplate, CopyWorkflow, UpgradeWorkflowTemplate, UpgradeWorkflow, CreateAdhocWorkflow, ResolveTeamFunction, EnsureWorkflowTemplate, SetProcessLayerStage, ActivateWorkflow, DeactivateWorkflow, SimulateApplicationWorkflowInstances, CreateWorkflow, StartAdhocWorkflow

### Monitor Freight Cost Allocation Document Items — `UI_LO_SETMAN_FCADOC_MON`

- **FrtCostAlcAcctgTransfStsKPI**: ID, Freight Cost Allocation Document, Posting Status, Posting Status Description, Documents, Company Code, Company Name, Settlement Document Type, Settlement Document Type Description
- **FrtCostAllocDocumentItemResult**: ID, Freight Cost Allocation Document, Document Item, Freight Order, Freight Booking, Settlement Document Type, Settlement Document Type Description, Settlement Document Category, Settlement Document Category Description, Settlement Process Type, Settl Proc Type Text, Settlement Process Category, Settlement Process Category Description, Posting Date, Adjustment Category, Adjustment Category Text, Posting Status, Posting Status Description, Document Date, Reference, Assignment, Application Status, Status Description, Status Group, Description, Company Code, Company Name, Purch. Organization, Purch. Org. Name, Purchasing Group, Purchasing Grp. Name, Sales Organization, Sales Organization Description, Distribution Channel, Distribution Channel Description, Division, Division Description, Sales Office, Sales Office Description, Sales Group, Sales Group Description, Created On, Created By, Created At, Last Changed On, Created Date Time, Created By User Full Name, Item Created By, Item Created By User Full Name, Item Created On, Item Created At, Item Created Date and Time, Item Last Changed On, Document Currency, Exchange Rate, Exchange Rate Type, Usage, Exchange Rate Fixed, Exchange Rate Date, Gross Amount, Net Amount, Document is Reversed, Reversed Document, Header Document Creation Activity Reason, Classification Cat., Classification Category Description, Fiscal Period, Incomplete Rsn, Text, Use Case Type
