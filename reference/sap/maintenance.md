# SAP reference — Maintenance

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 5

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Create Measurement Document for Technical Object | NWBC |  |
| Display Measurement Document | NWBC |  |
| Display Measuring Point | NWBC |  |
| Manage Teams and Responsibilities | FAIL |  |
| Manage Workflows for Maintenance Orders | SAPUI5 | io.bpm.sworkfloweditor |

## Data models behind the Fiori apps

### Manage Workflows for Maintenance Orders — `SWF_FLEX_DEF_SRV`

- **WorkflowTemplate**: Application Object ID, Scenario ID, Is Draft Entity, Scenario Version, File format version of XML resource, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **WorkflowOrder**: Scenario Id, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **AdhocWorkflow**: Application Object ID, Scenario ID, Is Draft Entity, Scenario Version, File format version of XML resource, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **WorkflowInstance**: Workflow Instance ID, Scenario ID, Scenario Version, File format version of XML resource, Mime Type, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name
- **Scenario**: Scenario ID, Subject, Description, Application Component, Creation SAP Release, Creation Time Stamp, Last Change SAP Release, Last Change Time Stamp, Content Development Allowed, Content Development Disallowed Reason
- **ScenarioVersion**: Scenario ID, Scenario Version, File format version of XML resource, Mime Type of Resource, Application Component, Creation SAP Release, Creation Time Stamp, Last Change SAP Release, Last Change Time Stamp
- **Workflow**: Process Definition ID, Scenario ID, Scenario Version, Subject, File format version of XML resource, Mime Type, Validity Start Time Stamp, Validity End Time Stamp, Status, Is Predelivered, Is Read Only, Language (ISO), Longtext Original Language, Creation User, Creation Time Stamp, Change User, Change Time Stamp, Creation User Display Name, Change User Display Name, Order Number
- **ExtensionWorkflowDefinition**: Scenario, ID, Name, Version, Created by, Created at
- *Actions:* CreateWorkflowTemplate, CopyWorkflow, UpgradeWorkflowTemplate, UpgradeWorkflow, CreateAdhocWorkflow, ResolveTeamFunction, EnsureWorkflowTemplate, SetProcessLayerStage, ActivateWorkflow, DeactivateWorkflow, SimulateApplicationWorkflowInstances, CreateWorkflow, StartAdhocWorkflow
