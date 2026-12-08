# SAP reference — HR

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 6

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Birthday List | SAPUI5 | hcm.fio.myreportings1 |
| HCM Processes | SAPUI5 | hcm.fio.processess1 |
| Manage Courses | SAPUI5 | hcm.fio.managetrainings1 |
| My Organizational Chart | SAPUI5 | hcm.fio.orgcharts1 |
| My Reporting | SAPUI5 | hcm.fio.myreportings1 |
| Timesheet Analytics – Activities | SAPUI5 | hcm.fio.timesheetactivitiess1 |

## Data models behind the Fiori apps

### HCM Processes — `UI_HCMPROCESS`

- **C_HCMProcAffcdObjQuickVw**: Object Type, Object Key, HCMProcessAffectedObjectName, Job Title, Position Short Text, Org.Unit Short Text, Employee/app.name, Organizational unit, OrganizationalUnitName, Position, PositionName, Email, Work Phone
- **C_HCMProcess**: ID, Process GUID, Number of Processes, Reference Number, Process, Process Name, Process Initiator, Role of Initiator, XI Scenario, Process Status, HCMProcessStatusCriticality, Completed Processes, Open Processes, Erroneous Processes, Type of Application, HCMNmbrOfPersAdminProcesses, HCMNmbrOfPersDevProcesses, Affected Object / Employee, Process Start Date, Process Start Time, Start Time Stamp, Time Difference, Process Completion Date, Process Completion Time, End Time Stamp, Total Execution Time, Internal UoM, Total Execution Time (Days), No. of Attachments, Error Occurred, Proc. Object Version, Bus. Initiator, Object Title, Object Type, Process Group, Effective Date, Calendar Month, Calendar Quarter, Calendar Week, Organizational unit, Average Execution Time, Process Error Rate, Average Processing Time, Average Retention Time, HCMProcessOpenRate, HCMProcessCompletionRate, Employee Personnel Area, Employee Personnel Subarea, Total Processing Time, Total Retention Time, Unit for Proc. Time, Unit for Ret. Period, Employee group, Employee subgroup, Employee Company Code, Employee Position
- **C_HCMProcessStep**: Technical Case Key, Step Name, Language key, Agent Process Step, Agent Role, Scenario Step, Status of Step, HCMProcStepStatusCriticality, Start Date of Step, Start Time of Step, Time Difference, End Date, End Time, End Time Stamp, Latest Start Date, Latest Start Time, Latest End Date, End of Step, Step End, Forwarding User, Number of Attachments, Status After Action, Business Status ID, Parent Process, Process, Change Time, Changed At, HCMProcessProcessingDuration, Unit for Proc. Time, Retention Time, Unit for Ret. Period, HCMProcProcessorName

### Manage Courses — `ui_hcm_lso_mgr_anlyts_v4`

- **C_HCMReportingEmplWaitListCrse**: Object ID, Object type, Reprting Typ, Course Name, Delivery Method, Location, Course Start Date, Fees, Plan version
- **C_HCMReportingEmployeeBooking**: Object ID, Object type, Reprting Typ, Course Name, Delivery Method, Course Schedule, Location, Fees, Booking Date, Plan version
- **C_HCMReportingEmployeeOptCrse**: Object ID, Object type, Course Start Date, Course End Date, Reprting Typ, Course Name, Booking Date, Booking Status, Course Completion Status, Plan version, __OperationControl, SAP__Messages
- **C_HCMReportingEmplCancelBook**: Object ID, Object type, Cancellation Date, Reprting Typ, Course Name, Cancellation Reason, Cancellation Fee, Delivery Method, Plan version, Course Type Abbr.
- **C_HCMReportingEmployees**: Object ID, Object type, Reporting Type Flag, Employee Name, Organisational Unit, No of Completed Course, Course Completion Status, Overall Compliance, Reporting Type, Position, Org. ID, Position ID, __OperationControl, SAP__Messages
- **C_HCMReportingEmployeePreBook**: Object ID, Object type, Prebook Period, Reprting Typ, Course Name, Location, Language, Delivery Method, Plan version, Course Type Abbr.
- **C_HCMReportingEmployeeMandCrse**: Object ID, Object type, Course Start Date, Course End Date, Reprting Typ, Course Name, Booking Date, Booking Status, Course Completion Status, Plan version, __EntityControl, __OperationControl, SAP__Messages
- *Actions:* Remove_opt, Remove, ChangeVal, Assign

### My Organizational Chart — `UI_HCMORGCHART`

- **OrgChartAttributeSet**: Application ID, Personnel Number, Object type, Extended object ID, Detail Config. ID, Attr. Group ID, Attribute ID, Attribute Type, Attribute Name, String
- **OrgChartAttributeGroupSet**: Application ID, Personnel Number, Detail Config. ID, Object type, Extended object ID, Attr. Group ID, Attribute Group Name
- **OrgChartNodeSet**: Application ID, View ID, Personnel Number, Extended object ID, Object type, Node Type ID, String, MIME type, HCM Fiori: String for Mimes, Attribute ID, Attribute Type, Detail Config. ID, Attribute Name
- **OrgChartNodeSet**: View ID, Node Type ID, Order, Show Icon, Show Picture, Show Num. Children, Node Type Color, Number of Attributes, Node Type Name
- **OrgChartObjectDetailSet**: Application ID, Personnel Number, Object type, Extended object ID, Detail Config. ID, String, MIME type, string for xml data
- **OrgChartViewSet**: Scenario ID, View ID, Order, Grouping Limit, Zoom Factor, Expand Down, Expand Up, View Name

### Timesheet Analytics – Activities — `UI_HCMACTUALACTIVITIES`

- **C_HCMActivityDetails**: ID, Personnel Number, Counter, Employee/app.name, Organizational unit, PS grouping, Calendar Date, Calendar Month, Calendar Year, Calendar Quarter, Calendar Week, Calendar Day, Year Quarter, Year Month, Year and Calendar Week, Week Day, Day of the year, Date, Hours Recorded, Amount, Number (unit), Sender Cost Center, Activity Type, Sending purch. order, Sending PO item, Sender Bus. Process, Activity number, Receiver cost center, WBS Internal ID, Receiver order, Network, Opertn task list no., Rec. sales order, RecSalesOrd. item, Receiver cost obj., Rec.business process, Profitab. Segmt No., Receiver Fund, Receiving Func. Area, Receiver Grant, Sender Fund, Sender Fnc.Area, Sender Grant, Receiver Budget Per., Sender Budget Per., Att./Absence type, Wage Type, Capacity ID, Split number, Trip Number, Material Document, Overtime comp. type, Tax area, Valuation basis, Currency, Extra pay ID, Pay Scale Group, Pay scale level, Premium number, Premium ID, Object type, Position, Controlling Area, Display Unit/Measure, Transaction Currency, Price, Object ID, Plant, Order category, Cost accnt. variants
- **C_HCMActualActivities**: ID, Counter, Employee, Employee Name, Organizational unit, Personnel area, Personnel subarea, Employee group, Employee subgroup, PS grouping, Employee Company Code, Calendar Date, Calendar Month, Calendar Year, Calendar Quarter, Calendar Week, Calendar Day, Year Quarter, Year Month, Year and Calendar Week, Week Day, Day of the year, Date, Hours Recorded, Total Hours (Current & Previous Year), Amount, Number (unit), Sender Cost Center, Activity Type, Sending purch. order, Sending PO item, Sender Bus. Process, Activity number, Receiver cost center, Receiver order, Network, Opertn task list no., Rec. sales order, RecSalesOrd. item, Receiver cost obj., Rec.business process, Profitab. Segmt No., Receiver Fund, Receiving Func. Area, Receiver Grant, Sender Fund, Sender Fnc.Area, Sender Grant, Receiver Budget Per., Sender Budget Per., Att./Absence type, Wage Type, Capacity ID, Split number, Trip Number, Material Document, Overtime comp. type, Tax area, Valuation basis, Currency, Extra pay ID, Pay Scale Group, Pay scale level, Premium number, Premium ID, Object type, Position, Controlling Area, Display Unit/Measure, Transaction Currency
- **C_HCMEmployeeQuickView**: Personnel Number, Employee/app.name, Organizational unit, HCMOrganizationalUnitName, Position, HCMPositionName, Email, Work Phone
