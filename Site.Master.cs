using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI.WebControls;

namespace MediSlot
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            HighlightActiveNav();

            bool isAdmin = Session["IsAdminAuthenticated"] != null && (bool)Session["IsAdminAuthenticated"];
            lnkAdmin.Text = "<svg class=\"icon\" aria-hidden=\"true\"><use href=\"#icon-settings\"></use></svg> " +
                (isAdmin ? "Admin Dashboard" : "Admin Portal");
            lnkAdmin.NavigateUrl = isAdmin ? "~/AdminPanel.aspx" : "~/AdminLogin.aspx";
            btnLogout.Visible = isAdmin;

            if (!IsPostBack)
            {
                LoadClinics();
            }
        }

        private void HighlightActiveNav()
        {
            string currentPage = Path.GetFileName(Request.Path)?.ToLowerInvariant() ?? "";

            lnkHome.CssClass = "nav-link";
            lnkDoctors.CssClass = "nav-link";
            lnkBot.CssClass = "nav-link";

            if (currentPage == "" || currentPage == "default.aspx")
                lnkHome.CssClass = "nav-link active";
            else if (currentPage == "availabledoctors.aspx")
                lnkDoctors.CssClass = "nav-link active";
            else if (currentPage == "bookingbot.aspx")
                lnkBot.CssClass = "nav-link active";
            else if (currentPage == "adminpanel.aspx" || currentPage == "adminlogin.aspx")
                lnkAdmin.Style["background"] = "#0077e6";
        }

        private void LoadClinics()
        {
            var connSetting = ConfigurationManager.ConnectionStrings["MediSlotConn"];
            if (connSetting == null) return;

            try
            {
                using (SqlConnection con = new SqlConnection(connSetting.ConnectionString))
                {
                    SqlDataAdapter sda = new SqlDataAdapter("SELECT ClinicID, ClinicName + ' (' + City + ')' AS DisplayName FROM Clinics ORDER BY ClinicID ASC", con);
                    DataTable dt = new DataTable();
                    sda.Fill(dt);

                    ddlTenantClinic.DataSource = dt;
                    ddlTenantClinic.DataTextField = "DisplayName";
                    ddlTenantClinic.DataValueField = "ClinicID";
                    ddlTenantClinic.DataBind();

                    if (Session["ClinicID"] != null && ddlTenantClinic.Items.FindByValue(Session["ClinicID"].ToString()) != null)
                    {
                        ddlTenantClinic.SelectedValue = Session["ClinicID"].ToString();
                    }
                    else if (ddlTenantClinic.Items.Count > 0)
                    {
                        Session["ClinicID"] = Convert.ToInt32(ddlTenantClinic.SelectedValue);
                    }
                }
            }
            catch
            {
                ddlTenantClinic.Items.Clear();
                ddlTenantClinic.Items.Add(new ListItem("MediSlot Central Clinic", "1"));
            }
        }

        protected void ddlTenantClinic_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlTenantClinic.SelectedValue, out int cid))
            {
                Session["ClinicID"] = cid;
                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Default.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}