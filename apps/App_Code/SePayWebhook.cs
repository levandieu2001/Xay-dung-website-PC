using System;
using System.Collections.Generic;
using System.Configuration;

using System.Globalization;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Script.Serialization;

namespace PCMComputer
{
    public sealed class SePayWebhook : IHttpHandler
    {
        private const string CodePattern = @"(?<![A-Z0-9])PC[A-F0-9]{20}(?![A-Z0-9])";

        public bool IsReusable { get { return false; } }

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";
            context.Response.SuppressFormsAuthenticationRedirect = true;
            context.Response.TrySkipIisCustomErrors = true;
            try
            {
                if (context.Request.HttpMethod != "POST")
                    throw new WebhookException(405, "POST required.");
                if (context.Request.ContentLength > 65536)
                    throw new WebhookException(413, "Webhook quá lớn.");
                byte[] body;
                using (var input = context.Request.InputStream)
                using (var output = new MemoryStream())
                {
                    var buffer = new byte[8192];
                    int count;
                    while ((count = input.Read(buffer, 0, buffer.Length)) > 0)
                    {
                        if (output.Length + count > 65536) throw new WebhookException(413, "Webhook quá lớn.");
                        output.Write(buffer, 0, count);
                    }
                    body = output.ToArray();
                }
                VerifySignature(context.Request.Headers, body);
                var packet = ParsePacket(body);
                string result = Settle(packet);
                WriteJson(context, new { success = true, result = result });
            }
            catch (WebhookException ex)
            {
                context.Response.StatusCode = ex.StatusCode;
                WriteJson(context, new { success = false, error = ex.Message });
            }
            catch(Exception ex)
            {
                System.Diagnostics.Trace.TraceError("SePay: {0}",ex);
                context.Response.StatusCode = 500;
                WriteJson(context, new { success = false, error = "Không thể xử lý webhook thanh toán." });
            }
        }

        private static Dictionary<string, object> ParsePacket(byte[] body)
        {
            if (body == null || body.Length == 0 || body.Length > 65536)
                throw new WebhookException(413, "Webhook không hợp lệ.");
            try
            {
                var raw = new UTF8Encoding(false, true).GetString(body);
                var data = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(raw);
                if (data == null) throw new FormatException();
                return data;
            }
            catch
            {
                throw new WebhookException(400, "Webhook cần JSON hợp lệ.");
            }
        }

        private static void VerifySignature(System.Collections.Specialized.NameValueCollection headers, byte[] body)
        {
            string secret = ReadSecret();
            string stamp = headers["X-SePay-Timestamp"] ?? "";
            string signature = headers["X-SePay-Signature"] ?? "";
            long unix;
            if (!long.TryParse(stamp, NumberStyles.None, CultureInfo.InvariantCulture, out unix))
                throw new WebhookException(401, "Thiếu timestamp webhook hợp lệ.");
            long now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
            if (Math.Abs(now - unix) > 300)
                throw new WebhookException(401, "Timestamp webhook đã hết hạn.");
            if (!Regex.IsMatch(signature, "^sha256=[A-Fa-f0-9]{64}$"))
                throw new WebhookException(401, "Thiếu chữ ký HMAC-SHA256.");

            byte[] prefix = Encoding.UTF8.GetBytes(stamp + ".");
            byte[] signed = new byte[prefix.Length + body.Length];
            Buffer.BlockCopy(prefix, 0, signed, 0, prefix.Length);
            Buffer.BlockCopy(body, 0, signed, prefix.Length, body.Length);
            string expected;
            using (var hmac = new HMACSHA256(Encoding.UTF8.GetBytes(secret)))
                expected = BitConverter.ToString(hmac.ComputeHash(signed)).Replace("-", "").ToLowerInvariant();
            if (!FixedEquals(expected, signature.Substring(7).ToLowerInvariant()))
                throw new WebhookException(401, "Chữ ký webhook không hợp lệ.");
        }

        public static string SimulatePayment(int orderId)
        {
            if (!Ops.IsPaymentTestMode) throw new InvalidOperationException("Chỉ bật mô phỏng trong chế độ QR thử nghiệm.");
            var rows=Ops.Query("SELECT q.*,o.ID_TAIKHOAN FROM dbo.PC_QR q JOIN dbo.DONHANG o ON q.Don=o.ID_DONHANG WHERE q.Don=@p0",orderId);
            if(rows.Rows.Count==0) throw new InvalidOperationException("Không tìm thấy đơn QR.");
            var r=rows.Rows[0];
            var packet=new Dictionary<string,object>();
            packet["id"]=DateTime.UtcNow.Ticks.ToString(CultureInfo.InvariantCulture);
            packet["accountNumber"]=r["TaiKhoan"].ToString();
            packet["subAccount"]=r["TaiKhoanAo"].ToString();
            packet["gateway"]=r["BankCode"].ToString();
            packet["content"]="PHANTOM TEST "+r["Ma"].ToString();
            packet["code"]=r["Ma"].ToString();
            packet["transferAmount"]=Convert.ToDecimal(r["Tien"]);
            packet["transferType"]="in";
            return Settle(packet);
        }
        private static string ReadSecret()
        {
            if (Ops.IsPaymentTestMode) return "PHANTOM-QA-SEPAY-TEST-SECRET-DO-NOT-USE";
            string path = Path.Combine(Ops.Folder,"sepay-hmac.txt");
            if (!File.Exists(path))
                throw new WebhookException(503, "Chưa cấu hình khóa webhook SePay.");
            string secret = File.ReadAllText(path).Trim();
            if (secret.Length < 32 || secret.Contains("\n") || secret.Contains("\r"))
                throw new WebhookException(503, "Khóa webhook SePay không hợp lệ.");
            return secret;
        }

        private static string Settle(Dictionary<string, object> packet)
        {
            long id;
            decimal amount;
            if (!long.TryParse(Text(packet, "id"), NumberStyles.None, CultureInfo.InvariantCulture, out id) || id <= 0 ||
                !decimal.TryParse(Text(packet, "transferAmount"), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out amount) ||
                amount <= 0 || amount > 9999999999999999m || decimal.Truncate(amount) != amount ||
                Text(packet, "transferType") != "in")
                return "ignored";

            string combined = (Text(packet, "code") + " " + Text(packet, "content")).ToUpperInvariant();
            var codes = Regex.Matches(combined, CodePattern).Cast<Match>().Select(m => m.Value).Distinct().ToList();
            if (codes.Count != 1) return "unmatched";

            string account = Text(packet, "accountNumber").Trim();
            string sub = Text(packet, "subAccount").Trim();
            string gateway = NormalizeBank(Text(packet, "gateway"));
            using (var c = DbHelper.GetConnection())
            {
                c.Open();
                using (var t=c.BeginTransaction())
                {
                    var table=Ops.Run(c,t,@"SELECT q.*,o.DA_THU_QR,o.TRANG_THAI_DON_HANG,o.TONG_TIEN
                        FROM dbo.PC_QR q JOIN dbo.DONHANG o WITH(UPDLOCK) ON q.Don=o.ID_DONHANG WHERE q.Ma=@p0",codes[0]);
                    if(table.Rows.Count==0) return "unmatched";
                    if(Ops.Run(c,t,"SELECT 1 FROM dbo.PC_GIAODICH WITH(UPDLOCK,HOLDLOCK) WHERE MaGD=@p0",id).Rows.Count>0)
                        return "duplicate";
                    var row=table.Rows[0];
                    string result="Đã nhận";
                    if (gateway!=NormalizeBank(row["BankCode"].ToString()) ||
                        !String.Equals(account,row["TaiKhoan"].ToString(),StringComparison.OrdinalIgnoreCase) ||
                        !String.Equals(sub,row["TaiKhoanAo"].ToString(),StringComparison.OrdinalIgnoreCase))
                        result="Sai tài khoản";
                    else if(amount!=(decimal)row["Tien"] || amount!=(decimal)row["TONG_TIEN"]) result="Sai số tiền";
                    else if(row["DA_THU_QR"]!=DBNull.Value) result="Chuyển thêm";
                    else if(row["TRANG_THAI_DON_HANG"].ToString()=="Đã hủy") result="Đơn đã hủy";
                    else
                        Ops.Run(c,t,@"UPDATE dbo.DONHANG SET DA_THU_QR=SYSDATETIME() WHERE ID_DONHANG=@p0;
                            INSERT dbo.LICHSUTRANGTHAIDONHANG(ID_DONHANG,TRANG_THAI,GHI_CHU,NGUOI_CAP_NHAT)
                            VALUES (@p0,@p1,N'Đã nhận đủ chuyển khoản QR',N'SePay')",row["Don"],row["TRANG_THAI_DON_HANG"]);
                    Ops.Run(c,t,"INSERT dbo.PC_GIAODICH(MaGD,Ma,Tien,KetQua) VALUES(@p0,@p1,@p2,@p3)",id,codes[0],amount,result);
                    t.Commit();
                    return result=="Đã nhận"?"paid":"review";
                }
            }
        }

        private static string Text(Dictionary<string, object> values, string key)
        {
            object value;
            return values != null && values.TryGetValue(key, out value) && value != null ? Convert.ToString(value, CultureInfo.InvariantCulture) : "";
        }

        private static string NormalizeBank(string value)
        {
            string bank = (value ?? "").Trim().ToUpperInvariant();
            return bank == "970418" ? "BIDV" : bank;
        }

        private static bool FixedEquals(string left, string right)
        {
            byte[] a = Encoding.ASCII.GetBytes(left ?? "");
            byte[] b = Encoding.ASCII.GetBytes(right ?? "");
            if (a.Length != b.Length) return false;
            int different = 0;
            for (int i = 0; i < a.Length; i++) different |= a[i] ^ b[i];
            return different == 0;
        }

        private static void WriteJson(HttpContext context, object value)
        {
            context.Response.Write(new JavaScriptSerializer().Serialize(value));
        }

        private sealed class WebhookException : Exception
        {
            public int StatusCode { get; private set; }
            public WebhookException(int statusCode, string message) : base(message) { StatusCode = statusCode; }
        }
    }
}
