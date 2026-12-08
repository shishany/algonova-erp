# SAP reference — Product lifecycle

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 3

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Global Process Route Workbench | NWBC |  |
| Manage Documents | SAPUI5 | pis4.idea.plm.documentmanagement |
| Manage Workflow Templates for Change Records | SAPUI5 | io.bpm.sworkfloweditor.templates.app |

## Data models behind the Fiori apps

### Manage Documents — `CV_DOCUMENT_MANAGE`

- **BusinessObjectKey**: SAP Object Type, SAP Obj Rep, Object Key, Name of Key Part 1, Value of Key Part 1, Name of Key Part 2, Value of Key Part 2, Name of Key Part 3, Value of Key Part 3, Name of Key Part 4, Value of Key Part 4, Name of Key Part 5, Value of Key Part 5, Name of Key Part 6, Value of Key Part 6
- **C_DocumentInfoRecordDescTP**: Document Type, Document, Document Version, Document Part, Language, Document Description, LongText ID, Name
- **C_DocumentInfoRecordObjLinkTP**: Document Type, Document, Document Version, Document Part, SAP Object, Object Key, Obj.Ctr, Object Description, Creation Time, Created By, Time of Change, Last Changed By, Deletion ind., Link status, DMS: GUID for Allocation of Long Texts, Object link status, Active, CAD indicator, View indicator, Table, Archive Flag
- **C_DocumentInfoRecordTP**: Document Number, Document Type, Description, Document Version, Document Part, Document, Document Draft Description, Document Status, DIR Key Concatenated, Changed On, Last Changed By, Last Changed By User Full Name, Created By, Created On, User, User Name, Source document part, Source version, IsDocInfoRecdStructure, Source Document, Document Description, Document Status Description, Criticality, CheckStatusCriticality, CAD Indicator, CAD Status Description, Deletion indicator, Delete Status Description, Created from CAD, Marked for Deletion, Side effect data, Lab/Office, Description of the Laboratory/Office, Authorization Group, Authorization Group Description
- **C_DocumentInfoRecordVersion**: Document, Document Part, Document Type, Document Version, Authorization Group, Document Status, DIR Key Concatenated
- **CharacteristicsGroup**: Context Id, Object, Number, Char. Group, Description, ValidationStatus
- **Characteristic**: Context Id, Sort Key, Object, Number, Internal char., Description, Format, Number Of Master Data Values, Template, With Template, Has Assigned Value, Inconsistent, Value Contradiction, Has Long Text, Int. Unit Meas., Required, Number of Chars, Formatted Value Range, Hidden, Addnl Values, No input, Single-value, Interval Values, Domain Has Interval Values, Change Timestamp, Dependency Object Number, Has Default Values, Values only set by Object Dependencies, Currency, Has Value Proposal, Proposal Confidence, Master Data Domain Has Interval Values
- **CharacteristicValue**: Context Id, Object, Number, Internal char., Char. Value ID, Int. Unit Meas., Currency, Code, Description, Dependency object number, Is Default Value, Is Excluded Value, Exclusion Type, Is Readonly, Set by Object Depende, Formatted Value from, Formatted Value to, Technical Value from, Technical Value to, Technical Value, Is Proposal, Proposal Confidence, Has High Precision, Is Selected, Technical Value Display, Sort Key, Is Master Data Value
- **ClassificationInstance**: Status, Context Id, Object, Semantic Object, Class Type, Class, Class Type Description, Description, Disable Add Assgmt, Disable Remove Assgmt, Enable Proposals
- **ConfigurationInstance**: Configuration Validation Status, Context Id, Configuration Validation Status Description, Configuration Instance, Parent Instance, Material, Material Description, Status, CFG Status Type, Status Description
- **Operation**: Group, Name, Ref TList type, Excl. Rtg. Item flag, Ref. group, Has PRT, Ref. group cntr, Has Component, Ref. sequence, Standard Value Key, Node, Oper./Act., Sequence, Task List Type, Group Counter, Control Key, Op. Short Text, Routing Node Type, Assgmt no., Work Center, Work Center Description
- **InconsistencyInformation**: Context Id, Instance Id, Int.no., Description, Depend type, Short Descript., Material, Has Documentation, Facet Inconsistency Type
- **TraceEntry**: BAdI Implementation, Routing Text, BAdI Name, Group, Node, Oper./Act., Sequence, Task List Type, Group Counter, BOM Comp. ID, Component, Item, Counter, PRT Item Count., Class, Context Id, String Value, Value ID, Entry Number, Formatted Value from, Formatted Value to, Has Detail, Has High Precision, Object, Interval Type, Message Type ID, Meta-Text, Routing Node ID, Routing Node Type, Int.no., Assgmt no., Dependency, Op. Short Text, Text for PRT, PRT, Roundtrip Number, SubProcedureIdx, Technical Value, Technical Value from, Technical Value to, Text Number, Level, Trace ID, Time stamp, Simulation Environment: Routing Tree ID, Value Set By, Variant Condition Value, Trace View Relevance
- **TraceObjectDependency**: Int.no., DepObjectID, Result Value Text, Result Type Text, SubProcedureIdx, Dependency
- **InconsistencyInformationDetail**: Context Id, Material, Dependency, Description, Instance Id
- **BOMNodeHeader**: BOM Comp. ID, BOM Internal ID, Header DraftUUID, BOM category, Usage, AlternativeBOM, BOM Status, Short Descript., Usage text, Des. BOM status
- **Sequence**: Sequence Desc., Excl. Rtg. Item flag, Lot Size From, Lot Size To, ObjectDependencyAssgmtNumber, Task List Unit, Alignment Key, Task List Type, Branch Operatn, Group, Return Operatn, Group Counter, Sequence
- **ChangeDocument**: Document Number, Context Id, Instance Id, Material, Description, Char. value ID, Change Ind., Text, Time Stamp
- **ConfigurationMaterialVariant**: Context Id, Object, Product, Plant, Int. object no., Product Description, Full Match, val. diff. no
- **ConfigurationDifferenceItem**: Difference ID, Parent Difference ID, Hierarchy Level, Drill state, Difference Type, Difference Item Type, Instance ID, Goup ID, Value ID From, Value ID To, Value From, Value To, Value Description, Component, Component Description
- **CharacteristicValueDetail**: Context Id, Object, Number, Char. value ID, Char. Value, Description, Excluded cstic, Code, Assgmt no.
- **UISettings**: Context Id, ETO Proc Type, BOM Change Allowed, Mode for BOM Fix
- **ConfigurationProfile**: Application, Context Id, BOMEXPLOSIONLEVEL, Changed On, Int. counter, Profile Name, CONFIGURATIONPROFILEPROCESS, Status config. prof., to, Valid From, Assgmt no., Changed By, Confble object, Full Name
- **RoutingNode**: Excl. Rtg. Item flag, Node ID, Tree ID, Parent Node Id, Drill-Down State, Node Level, Node Type, Context Id, BOO Type, BOO Group, BOO Variant, BOO Sequence, BOO Node, BOO Operation, BOO Branch Operation, BOO Return Operation, Assgmt number, Description
- **StandardValue**: Standard Value ID, Standard Value, Standard Value Unit of Measure, Standard Value Label
- *Actions:* CreateObjectLinkMultiKeys, C_DocumentInfoRecordTPCanceldir, C_DocumentInfoRecordTPChangestatus, C_DocumentInfoRecordTPCopyfromtemplate, C_DocumentInfoRecordTPSetactivation, C_DocumentInfoRecordTPSetdirfordelete, ClassificationInstanceAssign, ClassificationInstanceUnassign, CreateOrderBOM, LoadClassificationProposal, ActivateTrace, DeactivateTrace, ClearTrace, IsTraceActive, CalculateDifferences, DeleteBOMItem, ExplodeBOM, SwitchToETO, ClearCharacteristic, SetETOStatus, ComputeDefaultUoM, ValidateConfigurationInstance, ValidateConfiguration, SetPreferredVariant, CreateFullyMatchingProductVariant, ConfigurationLock, ConfigurationUnlock, ExplodeRouting, CalculatePricing, ResetConfiguration, CalculateAlternativeValues, CharacteristicValueAssign, CharacteristicValueUnassign, SetExpandPagingForCstics

### Manage Workflow Templates for Change Records — `SWF_FLEX_TEMPLATE_SRV`

- **C_WorkflowTemplate**: Template, Template Name, Scenario, Scenario Version, Application Component, Template Type, Workflow Stage, Creation Language, Created On, Created By, Changed On, Changed By
- *Actions:* C_WorkflowTemplateDelete_logical
