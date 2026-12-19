<%@ Page Language="C#" MasterPageFile="~/BoCucChung.Master" %>
<%@ Import Namespace="System" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Web" %>
<%@ Import Namespace="PCMComputer" %>
<script runat="server">
    protected DataRow qr;
    protected int id;
    protected string image,recipient,code;
    protected void Page_Load(object sender, EventArgs e)
    {
        var user=SecurityHelper.GetCurrentUser();
        if(user==null){Response.Redirect("DangNhap.aspx?returnUrl=DonHangCuaToi.aspx");return;}
        id=Ops.Num(Request.QueryString["id"]);
        Response.Cache.SetNoStore();
        var rows=Ops.Query(@"SELECT q.*,o.MA_DON_HANG,o.DA_THU_QR,o.TRANG_THAI_DON_HANG FROM dbo.PC_QR q JOIN dbo.DONHANG o ON q.Don=o.ID_DONHANG
            WHERE q.Don=@p0 AND (o.ID_TAIKHOAN=@p1 OR @p2=1)",id,user.UserId,SecurityHelper.IsStaffOrAdmin());
        if(rows.Rows.Count==0){Response.Redirect("DonHangCuaToi.aspx");return;}
        qr=rows.Rows[0];
        if(Request.QueryString["poll"]=="1"){
            Response.Clear();Response.ContentType="application/json";
            Response.Write(qr["DA_THU_QR"]!=DBNull.Value || qr["TRANG_THAI_DON_HANG"].ToString()=="Đã hủy"?"true":"false");
            Response.End();return;
        }
        code=qr["Ma"].ToString();
        recipient=qr["TaiKhoanAo"].ToString();
        if(recipient=="")recipient=qr["TaiKhoan"].ToString();
        image="https://qr.sepay.vn/img?acc="+HttpUtility.UrlEncode(recipient)+"&bank="+HttpUtility.UrlEncode(qr["BankCode"].ToString())+
            "&amount="+((decimal)qr["Tien"]).ToString("0")+"&des="+code+"&template=qronly";
    }
</script>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
<div class="ph" style="max-width:840px">
 <div class="ph-box">
 <div class="ph-row between"><h1>Thanh toán chuyển khoản</h1><a href="DonHangCuaToi.aspx?viewId=<%=id%>">Xem đơn hàng →</a></div>
 <p class="muted">Đơn <%=Ops.H(qr["MA_DON_HANG"])%></p>
 <% if(Ops.IsPaymentTestMode){ %><div class="tag" style="background:#fff7ed;color:#9a3412">Chế độ thử nghiệm · không trừ tiền ngân hàng</div><% } %>
 <% if(qr["TRANG_THAI_DON_HANG"].ToString()=="Đã hủy"){ %><div class="bad">Đơn đã hủy. Vui lòng không chuyển khoản.</div>
 <% }else if(qr["DA_THU_QR"]!=DBNull.Value){ %><div class="good"><h2>Đã nhận đủ <%=SecurityHelper.FormatCurrency((decimal)qr["Tien"])%></h2>SePay xác nhận lúc <%=((DateTime)qr["DA_THU_QR"]).ToString("HH:mm dd/MM/yyyy")%>. Bạn không cần chuyển lại.</div>
 <% }else{ %>
 <div class="ph-grid" style="grid-template-columns:repeat(auto-fit,minmax(min(100%,285px),1fr));align-items:center">
 <img class="ph-qr" referrerpolicy="no-referrer" src="<%=HttpUtility.HtmlAttributeEncode(image)%>" alt="QR chuyển khoản. Nếu ảnh không tải, dùng thông tin bên cạnh."/>
 <div><p class="muted">Số tiền cần chuyển</p><p class="amount"><%=SecurityHelper.FormatCurrency((decimal)qr["Tien"])%></p>
 <p><b><%=Ops.H(qr["BankCode"])%></b> · <%=Ops.H(recipient)%></p><p class="muted">Nội dung chuyển khoản</p>
 <p class="ph-code"><%=Ops.H(code)%></p>
 <button type="button" onclick="navigator.clipboard.writeText('<%=code%>').then(()=>this.textContent='Đã sao chép')">Sao chép nội dung</button>
 <div class="good" role="status" id="paymentState" style="margin-top:16px">Đang chờ ngân hàng xác nhận…</div>
 <small>Chuyển đúng số tiền và nội dung. Nếu đã chuyển, hãy giữ biên lai và không chuyển lần nữa.</small>
 <% if(Ops.IsPaymentTestMode){ %><button type="button" class="primary" style="margin-top:14px" onclick="fetch('SePayTest.ashx?id=<%=id%>').then(function(r){return r.json()}).then(function(x){if(x.success){location.reload()}else{alert(x.result||x.error||'Mô phỏng chưa thành công')}}).catch(function(){alert('Không gọi được chế độ thử nghiệm')})">Mô phỏng SePay nhận tiền</button><% } %>
 </div></div>
 <script>
 (function check(){setTimeout(async function(){
   try{const r=await fetch('ThanhToanQR.aspx?poll=1&id=<%=id%>',{cache:'no-store'});
   if(r.redirected){location.href=r.url;return}
   if(await r.json()){location.reload();return}
   document.getElementById('paymentState').textContent='Đang chờ ngân hàng xác nhận…';
   }catch(e){document.getElementById('paymentState').textContent='Mất kết nối. Đang thử lại…'}
   check();
 },4000)})();
 </script><% } %>
 </div>
</div></asp:Content>
