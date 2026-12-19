using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Collections.Generic;
using System.Linq;

namespace PCMComputer
{
    public static partial class Ops
    {
        public static DataTable Query(string sql, params object[] args)
        {
            using (var c = DbHelper.GetConnection()) { c.Open(); return Run(c,null,sql,args); }
        }

        public static DataTable Run(SqlConnection c,SqlTransaction t,string sql,params object[] args)
        {
            using (var cmd = new SqlCommand(sql,c,t))
            {
                for (int i=0;i<args.Length;i++) cmd.Parameters.AddWithValue("@p"+i,args[i]??DBNull.Value);
                var table = new DataTable();
                using (var adapter = new SqlDataAdapter(cmd)) adapter.Fill(table);
                return table;
            }
        }

        public static void StockContext(SqlConnection c,SqlTransaction t,string type,string who,string note)
        {
            Run(c,t,@"EXEC sys.sp_set_session_context N'loai',@p0;
                EXEC sys.sp_set_session_context N'nguoi',@p1;
                EXEC sys.sp_set_session_context N'ghichu',@p2;",type,who,note);
        }

        public static string Folder { get { return ConfigurationManager.AppSettings["PhantomFolder"]; } }
        public static bool IsPaymentTestMode
        {
            get
            {
                string mode = ConfigurationManager.AppSettings["PhantomPaymentMode"] ?? "Auto";
                if (string.Equals(mode, "Test", StringComparison.OrdinalIgnoreCase)) return true;
                if (string.Equals(mode, "Live", StringComparison.OrdinalIgnoreCase)) return false;
                try
                {
                    return !File.Exists(Path.Combine(Folder ?? "", "bank.json")) ||
                           !File.Exists(Path.Combine(Folder ?? "", "sepay-hmac.txt"));
                }
                catch { return true; }
            }
        }

        public static Dictionary<string,string> Bank()
        {
            try
            {
                string file = Path.Combine(Folder ?? "", "bank.json");
                if (!IsPaymentTestMode && File.Exists(file))
                    return new JavaScriptSerializer().Deserialize<Dictionary<string,string>>(File.ReadAllText(file));
            }
            catch { }
            return new Dictionary<string,string>(StringComparer.OrdinalIgnoreCase)
            {
                {"Bank","BIDV"}, {"Account","TEST-ACCOUNT"}, {"SubAccount","TEST-VA"},
                {"AccountHolder","PHANTOM TEST"}, {"Provider","SePay Test"}
            };
        }
        public static bool CanPay()
        {
            if (IsPaymentTestMode) return true;
            try
            {
                var b=Bank();
                return !string.IsNullOrWhiteSpace(b["Bank"]) && !string.IsNullOrWhiteSpace(b["Account"]) &&
                    File.ReadAllText(Path.Combine(Folder,"sepay-hmac.txt")).Trim().Length>=32;
            }
            catch { return false; }
        }
        public static void StartOrder(SqlConnection c,SqlTransaction t,int order,string code,OrderDTO dto,decimal amount)
        {
            StockContext(c,t,"Bán hàng",dto.Username,code);
            if (dto.PaymentMethod!="QR") return;
            var b=Bank();
            Run(c,t,@"INSERT dbo.PC_QR(Ma,Don,Tien,BankCode,TaiKhoan,TaiKhoanAo)
                VALUES (@p0,@p1,@p2,@p3,@p4,@p5)",
                "PC"+Guid.NewGuid().ToString("N").Substring(0,20).ToUpperInvariant(),order,amount,b["Bank"],b["Account"],b["SubAccount"]??"");
        }

        public static void Reserve(SqlConnection c,SqlTransaction t,int order,CartItem item)
        {
            Run(c,t,@"UPDATE d SET THANG_BH=p.SO_THANG_BAO_HANH FROM dbo.CHITIETDONHANG d JOIN dbo.SANPHAM p ON p.ID_SANPHAM=d.ID_SANPHAM
                WHERE d.ID_DONHANG=@p0 AND d.ID_SANPHAM=@p1;
                DECLARE @line int=(SELECT ID_CHITIETDONHANG FROM dbo.CHITIETDONHANG WHERE ID_DONHANG=@p0 AND ID_SANPHAM=@p1);
                ;WITH pick AS (SELECT TOP (@p2) * FROM dbo.PC_SERIAL WITH(UPDLOCK) WHERE SanPham=@p1 AND TinhTrang=N'Trong kho' ORDER BY Tao,Seri)
                UPDATE pick SET TinhTrang=N'Giữ cho đơn',ChiTiet=@line;",order,item.ProductId,item.Quantity);
        }

        public static string Transition(SqlConnection c, SqlTransaction t,int id,string status,string who)
        {
            DataRow o=Run(c,t,"SELECT * FROM dbo.DONHANG WHERE ID_DONHANG=@p0",id).Rows[0];
            if ((string)o["PHUONG_THUC_THANH_TOAN"]=="QR")
            {
                bool paid=o["DA_THU_QR"]!=DBNull.Value;
                if (!paid && status!="Đã hủy") return "Chưa có xác nhận chuyển khoản từ SePay.";
                if (paid && status=="Đã hủy" && (decimal)o["TIEN_HOAN"]!=(decimal)o["TONG_TIEN"]) return "Đơn đã thu tiền QR. Liên hệ cửa hàng để xử lý hoàn tiền trước khi hủy.";
            }
            if (status=="Đã hủy")
            {
                StockContext(c,t,"Hủy đơn",who,Convert.ToString(o["MA_DON_HANG"]));
                Run(c,t,@"UPDATE s SET ChiTiet=NULL,TinhTrang=N'Trong kho',BatDau=NULL,HetHan=NULL FROM dbo.PC_SERIAL s
                    JOIN dbo.CHITIETDONHANG d ON s.ChiTiet=d.ID_CHITIETDONHANG WHERE d.ID_DONHANG=@p0",id);
            }
            if (status=="Đã giao")
                Run(c,t,@"UPDATE s SET TinhTrang=N'Đã bán',BatDau=GETDATE(),HetHan=DATEADD(month,d.THANG_BH,GETDATE())
                    FROM dbo.PC_SERIAL s JOIN dbo.CHITIETDONHANG d ON s.ChiTiet=d.ID_CHITIETDONHANG
                    WHERE d.ID_DONHANG=@p0 AND s.TinhTrang=N'Giữ cho đơn'",id);
            return "";
        }

        public static string Label(OrderInfo o)
        {
            if(o.Refunded>0 && o.Refunded>=o.TotalAmount) return "Đã hoàn tiền";
            if(o.PaymentMethod!="QR") return "COD";
            if(o.OrderStatus=="Đã hủy") return "QR · Đã hủy";
            return o.QrPaid ? "QR · Đã nhận tiền" : "QR · Chờ thanh toán";
        }
        public static string Links(OrderInfo o)
        {
            string label=Label(o);
            string link=o.PaymentMethod=="QR" && !o.QrPaid && o.OrderStatus!="Đã hủy" ?
                "<a class='ph-link' href='ThanhToanQR.aspx?id="+o.OrderId+"'>Mở QR</a>" : "";
            return "<div class='ph-mini'><b>"+label+"</b> "+link+
                " <a class='ph-link' href='Xuat.ashx?id="+o.OrderId+"'>Hóa đơn PDF</a>"+
                (o.Refunded>0?"<br>Đã hoàn "+SecurityHelper.FormatCurrency(o.Refunded):"")+"</div>";
        }
        public static string H(object x) { return HttpUtility.HtmlEncode(Convert.ToString(x)); }
        public static int Num(string s) { int n; return int.TryParse(s,out n)?n:0; }
        public static string Token()
        {
            var session=HttpContext.Current.Session;
            if(session["PhToken"]==null) session["PhToken"]=Guid.NewGuid().ToString("N");
            return (string)session["PhToken"];
        }
        public static void Check(bool valid,string message)
        {
            if (!valid) throw new InvalidOperationException(message);
        }
    }
}
