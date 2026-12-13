namespace MediSlot
{
    public partial class AdminPanel
    {
        protected global::System.Web.UI.WebControls.Label lblTotalDoctors;
        protected global::System.Web.UI.WebControls.Label lblAvailDoctors;
        protected global::System.Web.UI.WebControls.Label lblTotalAppointments;
        protected global::System.Web.UI.WebControls.Label lblPendingRx;
        protected global::System.Web.UI.WebControls.Button btnTabDoctors;
        protected global::System.Web.UI.WebControls.Button btnTabSchedules;
        protected global::System.Web.UI.WebControls.Button btnTabPatients;
        protected global::System.Web.UI.WebControls.Panel pnlTabDoctors;
        protected global::System.Web.UI.WebControls.TextBox txtDocName;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvDoc;
        protected global::System.Web.UI.WebControls.RegularExpressionValidator revDoc;
        protected global::System.Web.UI.WebControls.TextBox txtSpecialty;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvSpec;
        protected global::System.Web.UI.WebControls.RegularExpressionValidator revSpec;
        protected global::System.Web.UI.WebControls.Button btnAddDoctor;
        protected global::System.Web.UI.WebControls.Label lblDocMsg;
        protected global::System.Web.UI.WebControls.GridView gvDoctors;
        protected global::System.Web.UI.WebControls.Panel pnlTabSchedules;
        protected global::System.Web.UI.WebControls.DropDownList ddlDoctors;
        protected global::System.Web.UI.WebControls.Calendar calSchedDate;
        protected global::System.Web.UI.WebControls.DropDownList ddlStartHour;
        protected global::System.Web.UI.WebControls.DropDownList ddlStartMin;
        protected global::System.Web.UI.WebControls.DropDownList ddlStartAmPm;
        protected global::System.Web.UI.WebControls.DropDownList ddlEndHour;
        protected global::System.Web.UI.WebControls.DropDownList ddlEndMin;
        protected global::System.Web.UI.WebControls.DropDownList ddlEndAmPm;
        protected global::System.Web.UI.WebControls.Button btnAddSchedule;
        protected global::System.Web.UI.WebControls.Label lblSchedMsg;
        protected global::System.Web.UI.WebControls.GridView gvSchedules;
        protected global::System.Web.UI.WebControls.Panel pnlTabPatients;
        protected global::System.Web.UI.WebControls.Panel pnlPrescription;
        protected global::System.Web.UI.WebControls.HiddenField hfRxAppointmentID;
        protected global::System.Web.UI.WebControls.Label lblRxPatient;
        protected global::System.Web.UI.WebControls.Label lblRxDoctor;
        protected global::System.Web.UI.WebControls.Label lblRxDate;
        protected global::System.Web.UI.WebControls.TextBox txtDiagnosis;
        protected global::System.Web.UI.WebControls.TextBox txtMedName;
        protected global::System.Web.UI.WebControls.DropDownList ddlDosage;
        protected global::System.Web.UI.WebControls.DropDownList ddlDuration;
        protected global::System.Web.UI.WebControls.DropDownList ddlTiming;
        protected global::System.Web.UI.WebControls.Button btnAddMedicineLine;
        protected global::System.Web.UI.WebControls.TextBox txtPrescription;
        protected global::System.Web.UI.WebControls.Button btnSaveRx;
        protected global::System.Web.UI.WebControls.Button btnCancelRx;
        protected global::System.Web.UI.WebControls.Label lblRxMsg;
        protected global::System.Web.UI.WebControls.Label lblSelectedDoctorHeader;
        protected global::System.Web.UI.WebControls.DropDownList ddlFilterDoctor;
        protected global::System.Web.UI.WebControls.Button btnResetFilter;
        protected global::System.Web.UI.WebControls.GridView gvAppointments;
    }
}