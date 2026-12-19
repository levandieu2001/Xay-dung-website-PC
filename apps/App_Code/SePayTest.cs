using System;
using System.Web;
using System.Collections.Generic;
using System.Web.Script.Serialization;
using System.Web.SessionState;
namespace PCMComputer
{
    public sealed class SePayTestHandler : IHttpHandler, IRequiresSessionState
    {
        public bool IsReusable { get { return false; } }
        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType="application/json";
            try
            {
                var user=SecurityHelper.GetCurrentUser();
                if(user==null){context.Response.StatusCode=401;Write(context,false,"Hãy đăng nhập.");return;}
                if(!Ops.IsPaymentTestMode){context.Response.StatusCode=404;Write(context,false,"Chế độ thử nghiệm đang tắt.");return;}
                int id=Ops.Num(context.Request.QueryString["id"]);
                var row=Ops.Query("SELECT ID_TAIKHOAN FROM dbo.DONHANG WHERE ID_DONHANG=@p0",id);
                if(row.Rows.Count==0 || ((int)row.Rows[0][0]!=user.UserId && !SecurityHelper.IsStaffOrAdmin())){context.Response.StatusCode=404;Write(context,false,"Không tìm thấy đơn.");return;}
                string result=SePayWebhook.SimulatePayment(id);
                Write(context,result=="paid",result);
            }
            catch(Exception ex){context.Response.StatusCode=400;Write(context,false,ex.Message);}
        }
        private static void Write(HttpContext context,bool success,string message)
        {
            var data=new Dictionary<string,object>();
            data["success"]=success;
            data[success?"result":"error"]=message;
            context.Response.Write(new JavaScriptSerializer().Serialize(data));
        }
    }
}
