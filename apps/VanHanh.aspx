<%@ Page Language="C#" MasterPageFile="~/BoCucChung.Master" %>
<%@ Import Namespace="System" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Web" %>
<%@ Import Namespace="PCMComputer" %>
<script runat="server">
 protected UserInfo user;
 protected string tab, msg, search;
 protected bool bad, staff, admin;
 protected int id;
 protected DataTable products;
 protected string Money(object x){return SecurityHelper.FormatCurrency(Convert.ToDecimal(x));}
 protected string DateLabel(object x){return x==DBNull.Value?"—":Convert.ToDateTime(x).ToString("dd/MM/yyyy");}
 protected string Nav(string key,string label,string icon){
    return "<a class='"+(tab==key?"on":"")+"' href='VanHanh.aspx?tab="+key+"'><i class='fa-solid fa-"+icon+"'></i>"+label+"</a>";
 }
 protected void Page_Load(object sender,EventArgs e){
    Response.Cache.SetNoStore();
    user=SecurityHelper.GetCurrentUser();
    if(user==null){Response.Redirect("DangNhap.aspx?returnUrl=VanHanh.aspx");return;}
    staff=SecurityHelper.IsStaffOrAdmin();admin=SecurityHelper.IsAdmin();
    tab=Request.QueryString["tab"]??(staff?"kho":"thich");
    if(tab=="xuat" && !admin){Response.Redirect("VanHanh.aspx?tab=kho");return;}
    if(tab!="thich" && tab!="don" && (!staff || Array.IndexOf(new[]{"kho","seri","bh","tra","lienhe","qr","xuat"},tab)<0)){Response.Redirect("VanHanh.aspx?tab=thich");return;}
    id=Ops.Num(Request.QueryString["id"]);
    search=(Request.QueryString["q"]??"").Trim(); if(search.Length>100)search=search.Substring(0,100);
    msg=Session["PhMessage"] as string;Session.Remove("PhMessage");
    if(Request.HttpMethod=="POST"){
        try {
            if(Request.Form["op"]=="stock"){
                var key="stock-"+Convert.ToString(ViewState["stockKey"]);
                Ops.Check(ViewState["stockKey"]!=null && Session[key]==null,"Phiếu này đã ghi. Vui lòng tải lại trang.");
                Session["PhMessage"]=Ops.Action();
                Session[key]=true;
            } else Session["PhMessage"]=Ops.Action();
        }
        catch(InvalidOperationException ex){bad=true;msg=ex.Message;}
        catch(System.Data.SqlClient.SqlException ex){bad=true;System.Diagnostics.Trace.TraceError("{0}",ex);
            msg=ex.Number==2627||ex.Number==2601?"Serial hoặc phiếu này đã tồn tại.":"Không thể lưu. Hãy kiểm tra số lượng, serial và trạng thái hiện tại."; }
        if(!bad){Response.Redirect("VanHanh.aspx?tab="+tab+"&id="+id+"&q="+HttpUtility.UrlEncode(search));return;}
    }
    if(tab=="kho")ViewState["stockKey"]=Guid.NewGuid().ToString("N");
    if(tab=="kho" || tab=="seri")products=Ops.Query("SELECT ID_SANPHAM,MA_SAN_PHAM,TEN_SAN_PHAM,SO_LUONG_TON FROM dbo.SANPHAM ORDER BY MA_SAN_PHAM");
 }
</script>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
<div class="ph">
 <div class="ph-row between"><h1><%=tab=="thich"?"Sản phẩm yêu thích":tab=="don"?"Bảo hành và đổi trả":"Vận hành cửa hàng"%></h1>
 <a href="<%=staff?(admin?"QuanTri.aspx":"NhanVien.aspx"):"DonHangCuaToi.aspx"%>">← <%=staff?"Quản lý bán hàng":"Đơn hàng của tôi"%></a></div>
 <div class="ph-nav">
 <% if(staff && tab!="thich" && tab!="don"){ %>
 <%=Nav("kho","Kho hàng","boxes-stacked")%><%=Nav("seri","Serial","barcode")%><%=Nav("bh","Bảo hành","screwdriver-wrench")%>
 <%=Nav("tra","Đổi trả","rotate-left")%><%=Nav("lienhe","Liên hệ","inbox")%><%=Nav("qr","Giao dịch QR","qrcode")%>
 <% if(admin){ %><%=Nav("xuat","Báo cáo & sao lưu","file-excel")%><% } %>
 <% }else{ %><%=Nav("thich","Yêu thích","heart")%><%=Nav("don","Bảo hành & đổi trả","shield-halved")%>
 <a href="DonHangCuaToi.aspx">Đơn hàng</a><a href="SanPham.aspx">Tiếp tục mua sắm</a><% } %>
 </div>
 <input type="hidden" name="phToken" value="<%=Ops.Token()%>"/>
 <% if(!String.IsNullOrEmpty(msg)){ %><div role="alert" class="<%=bad?"bad":"good"%>"><%=Ops.H(msg)%></div><% } %>
 <% if(tab=="kho" || tab=="seri" || tab=="bh" || tab=="lienhe" || tab=="tra" || tab=="qr"){ %>
 <div class="ph-row" style="margin-bottom:15px">
 <input id="queryOps" style="width:340px" placeholder="<%=tab=="lienhe"?"Tên, email, số điện thoại hoặc nội dung":tab=="kho"?"Mã sản phẩm, người lập hoặc ghi chú":tab=="bh"?"Tìm theo số serial":tab=="qr"?"Mã đơn hoặc nội dung chuyển khoản":"Mã đơn, sản phẩm hoặc serial"%>" value="<%=HttpUtility.HtmlAttributeEncode(search)%>" onkeydown="if(event.key==='Enter'){event.preventDefault();document.getElementById('findOps').click()}"/>
 <button type="button" id="findOps" onclick="location.href='VanHanh.aspx?tab=<%=tab%>&amp;q='+encodeURIComponent(document.getElementById('queryOps').value)">Tìm kiếm</button>
 <% if(search!=""){%><a href="VanHanh.aspx?tab=<%=tab%>">Xóa lọc</a><%}%></div>
 <% } %>
 <% if(tab=="kho" || tab=="seri"){ %>
 <div class="ph-grid">
 <div class="ph-box"><h2><%=tab=="kho"?"Lập phiếu kho":"Gắn serial"%></h2>
 <label>Sản phẩm<select id="pcProd" name="product" onchange="showBalance()"><option value="">Chọn sản phẩm</option>
 <% foreach(DataRow p in products.Rows){%><option data-stock="<%=p[3]%>" value="<%=p[0]%>"><%=Ops.H(p[1])%> · <%=Ops.H(p[2])%></option><%}%></select></label>
 <input type="hidden" id="expected" name="expected"/><p class="tag" id="stockNow">Chưa chọn sản phẩm</p>
 <script>function showBalance(){var s=document.getElementById('pcProd'),n=s.options[s.selectedIndex].dataset.stock;document.getElementById('expected').value=n||'';document.getElementById('stockNow').textContent=n?'Tồn hệ thống · '+n:'Chưa chọn sản phẩm'}</script>
 <% if(tab=="kho"){%>
 <label>Loại phiếu<select name="mode" onchange="document.getElementById('qtyLabel').textContent=this.value==='Kiểm kê'?'Tồn thực tế sau kiểm đếm':'Số lượng'"><option>Nhập kho</option><option>Xuất kho</option><option>Kiểm kê</option></select></label>
 <label><span id="qtyLabel">Số lượng</span><input type="number" min="0" max="1000000" name="qty" value="1"/></label>
 <label>Serial nếu có<textarea rows="3" name="serials" placeholder="Mỗi dòng một serial"></textarea></label>
 <small>Kiểm kê dùng số tồn thực tế. Khi xuất máy đã gắn serial, nhập mã tương ứng.</small>
 <label>Lý do hoặc chứng từ<input name="note" maxlength="500" placeholder="Ví dụ: Phiếu nhập NCC-012"/></label>
 <button name="op" class="primary" value="stock">Lưu phiếu kho</button>
 <% }else{ %>
 <label>Serial<input name="sn" maxlength="80" placeholder="Mã trên thân máy"/></label>
 <label>Mã đơn nếu đã bán<input name="orderCode" maxlength="30" placeholder="Để trống nếu còn trong kho"/></label>
 <p class="muted">Gắn cho máy chưa có serial, không thay đổi tồn kho. Khi bán, hệ thống ưu tiên máy nhập trước. Bảo hành tính từ ngày giao.</p>
 <button class="primary" name="op" value="attach">Gắn serial</button>
 <% } %></div>
 <div class="ph-box">
 <% if(tab=="kho"){
 var log=Ops.Query(@"SELECT TOP 200 * FROM dbo.PC_KHO WHERE MaSP LIKE @p0 OR Nguoi LIKE @p0 OR GhiChu LIKE @p0 ORDER BY Id DESC","%"+search+"%");%>
 <h2>Lịch sử nhập và xuất</h2><p class="muted">200 phiếu gần nhất, gồm cả đơn hàng và điều chỉnh tự động.</p>
 <div class="scroll"><table><thead><tr><th>Phiếu</th><th>Sản phẩm</th><th>Trước → Sau</th><th>Người lập</th><th>Chứng từ / Lý do</th></tr></thead><tbody>
 <%foreach(DataRow r in log.Rows){%><tr><td>#<%=r["Id"]%> · <%=Ops.H(r["Loai"])%><br><small><%=((DateTime)r["Tao"]).ToString("dd/MM HH:mm")%></small></td><td><%=Ops.H(r["MaSP"])%></td><td><%=r["Truoc"]%> → <b><%=r["Sau"]%></b></td><td><%=Ops.H(r["Nguoi"])%></td><td><%=Ops.H(r["GhiChu"])%></td></tr><%}%>
 </tbody></table></div><%if(log.Rows.Count==0){%><p class="empty">Chưa có phiếu kho phù hợp.</p><%}%>
 <% }else{var serials=Ops.Query(@"SELECT TOP 200 s.*,p.MA_SAN_PHAM,o.MA_DON_HANG FROM dbo.PC_SERIAL s JOIN dbo.SANPHAM p ON p.ID_SANPHAM=s.SanPham
    LEFT JOIN dbo.CHITIETDONHANG d ON d.ID_CHITIETDONHANG=s.ChiTiet LEFT JOIN dbo.DONHANG o ON d.ID_DONHANG=o.ID_DONHANG
    WHERE s.Seri LIKE @p0 OR p.MA_SAN_PHAM LIKE @p0 OR o.MA_DON_HANG LIKE @p0 ORDER BY s.Tao DESC","%"+search+"%"); %>
 <h2>Danh sách serial</h2><div class="scroll"><table><thead><tr><th>Serial / Mã SP</th><th>Trạng thái</th><th>Đơn hàng</th><th>Hết bảo hành</th></tr></thead><tbody>
 <% foreach(DataRow r in serials.Rows){ %><tr><td><a href="VanHanh.aspx?tab=bh&amp;q=<%=HttpUtility.UrlEncode(r["Seri"].ToString())%>"><%=Ops.H(r["Seri"])%></a><br><%=Ops.H(r["MA_SAN_PHAM"])%></td>
 <td><%=Ops.H(r["TinhTrang"])%></td><td><%=Ops.H(r["MA_DON_HANG"])%></td><td><%=DateLabel(r["HetHan"])%></td></tr><%}%>
 </tbody></table></div><%if(serials.Rows.Count==0){%><div class="empty">Chưa có serial phù hợp.</div><%}%>
 <% } %></div></div>
 <% }else if(tab=="bh"){
 var tickets=Ops.Query(@"SELECT TOP 100 * FROM dbo.PC_BAOHANH WHERE Seri LIKE @p0 ORDER BY IIF(Tra IS NULL,0,1),Id DESC","%"+search+"%");
 var info=Ops.Query("SELECT * FROM dbo.PC_SERIAL WHERE Seri=@p0",search);%>
 <div class="ph-grid"><div class="ph-box"><h2>Tiếp nhận bảo hành</h2>
 <%if(info.Rows.Count>0){var sr=info.Rows[0];%><p class="tag"><%=Ops.H(sr["TinhTrang"])%> · Hết hạn <%=DateLabel(sr["HetHan"])%></p><%}%>
 <label>Serial<input name="sn" maxlength="80" value="<%=HttpUtility.HtmlAttributeEncode(search)%>"/></label>
 <label>Tình trạng máy<textarea name="fault" rows="4" maxlength="500"></textarea></label><button class="primary" name="op" value="openWarranty">Tạo phiếu bảo hành</button></div>
 <div class="ph-box"><h2>Lịch sử bảo hành</h2>
 <% foreach(DataRow r in tickets.Rows){ %><div class="item"><h3>#<%=r["Id"]%> · <%=Ops.H(r["Seri"])%> · <%=DateLabel(r["Tao"])%></h3><p><%=Ops.H(r["MoTa"])%></p>
 <%if(r["Tra"]==DBNull.Value){%><div class="ph-row"><input name="answer<%=r["Id"]%>" placeholder="Kết quả xử lý" maxlength="500"/><button name="op" value="closeWarranty:<%=r["Id"]%>">Xác nhận trả máy</button></div>
 <%}else{%><p class="good">Đã trả <%=DateLabel(r["Tra"])%> · <%=Ops.H(r["KetQua"])%></p><%}%></div><%}%>
 <%if(tickets.Rows.Count==0){%><p class="empty">Chưa có phiếu bảo hành phù hợp.</p><%}%></div></div>
 <% }else if(tab=="lienhe"){
 var contacts=Ops.Query(@"SELECT TOP 150 * FROM dbo.LIENHE WHERE CONCAT(HO_TEN,' ',SO_DIEN_THOAI,' ',THU_DIEN_TU,' ',TIEU_DE,' ',NOI_DUNG) LIKE @p0 ORDER BY DA_XU_LY,ID_LIENHE DESC","%"+search+"%");%>
 <div class="ph-box"><h2>Hộp thư khách hàng</h2><p class="muted">Liên hệ chưa xử lý hiển thị trước. Ghi chú chỉ dành cho nhân viên, không gửi tự động cho khách.</p>
 <%foreach(DataRow r in contacts.Rows){var k=r["ID_LIENHE"];%><div class="item"><span class="tag"><%=Convert.ToBoolean(r["DA_XU_LY"])?"Đã xử lý":r["NHAN_VIEN"]==DBNull.Value?"Mới":"Đang xử lý"%></span>
 <h3>#<%=k%> · <%=Ops.H(r["HO_TEN"])%> · <%=Ops.H(r["TIEU_DE"])%></h3>
 <p class="muted"><%=DateLabel(r["NGAY_TAO"])%> · <%=Ops.H(r["THU_DIEN_TU"])%> · <%=Ops.H(r["SO_DIEN_THOAI"])%> · <%=Ops.H(r["NHAN_VIEN"])%></p><p><%=Ops.H(r["NOI_DUNG"])%></p>
 <label>Ghi chú xử lý<textarea name="answer<%=k%>" maxlength="1000" rows="2"><%=Ops.H(r["GHI_CHU_NV"])%></textarea></label>
 <div class="ph-row"><button name="op" value="contact:<%=k%>">Đang xử lý</button><button name="op" class="primary" value="done:<%=k%>">Đánh dấu đã xử lý</button></div></div><%}%>
 <%if(contacts.Rows.Count==0){%><p class="empty">Không có liên hệ phù hợp.</p><%}%></div>
 <% }else if(tab=="qr"){
 var transfers=Ops.Query(@"SELECT TOP 200 q.Ma,q.Tien,q.Don,o.MA_DON_HANG,o.TRANG_THAI_DON_HANG,o.TIEN_HOAN,g.MaGD,g.Tien AS Nhan,g.KetQua,g.Tao
    FROM dbo.PC_QR q JOIN dbo.DONHANG o ON o.ID_DONHANG=q.Don LEFT JOIN dbo.PC_GIAODICH g ON g.Ma=q.Ma
    WHERE q.Ma LIKE @p0 OR o.MA_DON_HANG LIKE @p0 ORDER BY q.Don DESC,g.Tao DESC","%"+search+"%"); %>
 <div class="ph-box"><h2>Đối soát QR · SePay</h2><p class="muted">Kiểm tra riêng các khoản sai số tiền, chuyển thêm hoặc đến sau khi hủy. Hệ thống không tự ghi nhận các khoản này vào đơn.</p>
 <div class="scroll"><table><thead><tr><th>Đơn hàng</th><th>Nội dung QR</th><th>Cần thu</th><th>Giao dịch</th><th>Tiền báo về</th><th>Kết quả</th></tr></thead><tbody>
 <%foreach(DataRow r in transfers.Rows){%><tr><td><a href="ThanhToanQR.aspx?id=<%=r["Don"]%>"><%=Ops.H(r["MA_DON_HANG"])%></a></td><td><%=r["Ma"]%></td><td><%=Money(r["Tien"])%></td>
 <td><%=r["MaGD"]%><br><%=DateLabel(r["Tao"])%></td><td><%=r["Nhan"]==DBNull.Value?"—":Money(r["Nhan"])%></td><td><%=r["KetQua"]==DBNull.Value?(r["TRANG_THAI_DON_HANG"].ToString()=="Đã hủy"?"Đã hủy":"Chờ thanh toán"):Ops.H(r["KetQua"])%>
 <% if((decimal)r["TIEN_HOAN"]>0){%><br>Đã hoàn <%=Money(r["TIEN_HOAN"])%><% }
 if(admin && r["KetQua"].ToString()=="Đã nhận" && (r["TRANG_THAI_DON_HANG"].ToString()=="Chờ xác nhận" || r["TRANG_THAI_DON_HANG"].ToString()=="Đang chờ vận chuyển")){ %>
 <details><summary style="cursor:pointer;color:#3447a9">Hoàn tiền trước giao</summary>
 <p>Chuyển trả toàn bộ tiền cho khách trước. Web chỉ ghi nhận và hủy đơn.</p>
 <input name="receipt<%=r["Don"]%>" maxlength="200" placeholder="Mã biên nhận" />
 <label><input type="checkbox" name="confirmRefund<%=r["Don"]%>" value="1"/> Đã hoàn đủ <%=Money(r["Tien"])%></label>
 <button class="danger" name="op" value="preRefund:<%=r["Don"]%>">Ghi nhận và hủy đơn</button></details><%}%>
 </td></tr><%}%>
 </tbody></table></div><%if(transfers.Rows.Count==0){%><p class="empty">Chưa có đơn QR phù hợp.</p><%}%></div>
 <% }else if(tab=="xuat" && admin){ %>
 <div class="ph-grid" style="grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr))">
 <div class="ph-box"><h2>Báo cáo Excel</h2><p class="muted">Lọc theo ngày tạo đơn và ngày lập phiếu. Tồn kho là số hiện tại.</p>
 <label>Từ ngày<input type="date" id="reportFrom"/></label><label>Đến ngày<input type="date" id="reportTo"/></label>
 <button class="primary" type="button" onclick="var f=document.getElementById('reportFrom').value,t=document.getElementById('reportTo').value;if(f&amp;&amp;t&amp;&amp;f&gt;t){alert('Kiểm tra lại khoảng ngày');return;}location.href='Xuat.ashx?excel=1&amp;from='+f+'&amp;to='+t">Tải báo cáo .xlsx</button></div>
 <div class="ph-box"><h2>Sao lưu SQL Server</h2>
 <%var logPath=System.IO.Path.Combine(Ops.Folder??"","backup.log");var last=System.IO.File.Exists(logPath)?System.Linq.Enumerable.LastOrDefault(System.IO.File.ReadLines(logPath)):""; %>
 <p>Máy cửa hàng · 22 giờ mỗi ngày</p><p class="muted">Tác vụ Windows chạy khi tài khoản cài đặt đăng nhập. Sau khi sao lưu, SQL Server kiểm tra bản sao bằng RESTORE VERIFYONLY.</p>
 <div class="<%=last!=null && last.Contains(" OK ")?"good":"bad"%> wrap"><%=String.IsNullOrWhiteSpace(last)?"Chưa có nhật ký sao lưu trên máy này.":Ops.H(last)%></div>
 <small>Giữ thêm bản sao ngoài máy và kiểm tra dung lượng định kỳ.</small></div></div>
 <% }else if(tab=="thich"){
 var fav=Ops.Query(@"SELECT p.* FROM dbo.PC_THICH f JOIN dbo.SANPHAM p ON p.ID_SANPHAM=f.SanPham WHERE f.Khach=@p0 ORDER BY f.Tao DESC",user.UserId); %>
 <div class="ph-box"><h2>Đã lưu <%=fav.Rows.Count%> sản phẩm</h2>
 <%foreach(DataRow r in fav.Rows){%><div class="ph-row item between"><div style="flex:1;min-width:210px"><a href="ChiTietSanPham.aspx?id=<%=r["ID_SANPHAM"]%>"><%=Ops.H(r["TEN_SAN_PHAM"])%></a><p class="ph-money"><%=Money(r["GIA_BAN"])%></p></div>
 <%if(r["TRANG_THAI"].ToString()=="Đang kinh doanh" && (int)r["SO_LUONG_TON"]>0){%><button type="button" class="primary" onclick="addToCartAjax(<%=r["ID_SANPHAM"]%>,1,event)">Thêm vào giỏ</button><%}else{%><span class="tag">Tạm hết hàng</span><%}%>
 <button name="op" value="unlike:<%=r["ID_SANPHAM"]%>">Bỏ lưu</button></div><%}%>
 <%if(fav.Rows.Count==0){%><div class="empty"><p>Bấm trái tim ở trang chi tiết sản phẩm để lưu vào đây.</p><a href="SanPham.aspx">Khám phá sản phẩm →</a></div><%}%></div>
 <% }else if(tab=="tra" || tab=="don"){
 bool customer=tab=="don";
 if(customer){
 var lines=Ops.Query(@"SELECT d.*,o.MA_DON_HANG,o.NGAY_CAP_NHAT FROM dbo.CHITIETDONHANG d JOIN dbo.DONHANG o ON o.ID_DONHANG=d.ID_DONHANG
    WHERE o.ID_TAIKHOAN=@p0 AND (@p1=0 OR o.ID_DONHANG=@p1) AND o.TRANG_THAI_DON_HANG=N'Đã giao' ORDER BY d.ID_DONHANG DESC",user.UserId,id);
 var serials=Ops.Query(@"SELECT s.*,b.Tao AS NgayNhan,b.MoTa,b.Tra,b.KetQua FROM dbo.PC_SERIAL s JOIN dbo.CHITIETDONHANG d ON d.ID_CHITIETDONHANG=s.ChiTiet
    JOIN dbo.DONHANG o ON o.ID_DONHANG=d.ID_DONHANG LEFT JOIN dbo.PC_BAOHANH b ON b.Seri=s.Seri
    WHERE o.ID_TAIKHOAN=@p0 AND s.TinhTrang=N'Đã bán' ORDER BY b.Id DESC",user.UserId); %>
 <div class="ph-box"><h2>Sản phẩm đã giao</h2><p class="muted">Mỗi yêu cầu áp dụng cho toàn bộ số lượng của một dòng hàng. Cửa hàng sẽ kiểm tra trước khi đổi hoặc hoàn tiền.</p>
 <%foreach(DataRow r in lines.Rows){int k=(int)r["ID_CHITIETDONHANG"]; %>
 <div class="item"><span class="tag"><%=Ops.H(r["MA_DON_HANG"])%></span><h3><%=Ops.H(r["TEN_SAN_PHAM"])%> × <%=r["SO_LUONG"]%></h3>
 <p>Bảo hành <%=r["THANG_BH"]%> tháng · <a href="ChiTietSanPham.aspx?id=<%=r["ID_SANPHAM"]%>#danhgia">Đánh giá sản phẩm</a></p>
 <% foreach(DataRow sr in serials.Select("ChiTiet="+k)){ %><p class="muted">Serial <b><%=Ops.H(sr["Seri"])%></b> · Hạn <%=DateLabel(sr["HetHan"])%>
 <%if(sr["NgayNhan"]!=DBNull.Value){%> · Tiếp nhận <%=DateLabel(sr["NgayNhan"])%> · <%=sr["Tra"]==DBNull.Value?"Đang xử lý":Ops.H(sr["KetQua"])%><%}%></p><%}%>
 <div class="ph-row"><select name="kind<%=k%>"><option>Đổi hàng</option><option>Trả hàng</option></select>
 <input style="flex:1;min-width:190px" name="reason<%=k%>" maxlength="500" placeholder="Mô tả lý do và tình trạng sản phẩm"/><button name="op" value="request:<%=k%>">Gửi yêu cầu</button></div></div><%}%>
 <%if(lines.Rows.Count==0){%><div class="empty">Chưa có sản phẩm đã giao.</div><%}%></div><% } %>
 <%var returns=Ops.Query(@"SELECT TOP 200 r.*, d.TEN_SAN_PHAM,d.SO_LUONG,o.MA_DON_HANG,o.ID_DONHANG,
    ISNULL(ROUND(CAST(x.total AS decimal(19,2))*o.TONG_TIEN/NULLIF(o.TAM_TINH,0),0)-
    ROUND((CAST(x.total AS decimal(19,2))-d.THANH_TIEN)*o.TONG_TIEN/NULLIF(o.TAM_TINH,0),0),0) net
    FROM dbo.PC_PHIEU r JOIN dbo.CHITIETDONHANG d ON r.ChiTiet=d.ID_CHITIETDONHANG JOIN dbo.DONHANG o ON o.ID_DONHANG=d.ID_DONHANG
    CROSS APPLY(SELECT SUM(z.THANH_TIEN) total FROM dbo.CHITIETDONHANG z WHERE z.ID_DONHANG=d.ID_DONHANG AND z.ID_CHITIETDONHANG<=r.ChiTiet)x
    WHERE (@p0=0 OR (o.ID_TAIKHOAN=@p1 AND (@p2=0 OR o.ID_DONHANG=@p2))) AND
        (o.MA_DON_HANG LIKE @p3 OR d.TEN_SAN_PHAM LIKE @p3 OR d.MA_SAN_PHAM LIKE @p3)
    ORDER BY r.Dong,r.Id DESC",customer,user.UserId,id,"%"+search+"%"); %>
 <div class="ph-box"><h2>Phiếu đổi trả</h2>
 <%foreach(DataRow r in returns.Rows){int k=(int)r["Id"];bool refund=r["Loai"].ToString()=="Trả hàng";%>
 <div class="item"><div class="ph-row between"><h3>#<%=k%> · <%=Ops.H(r["Loai"])%> · <a href="DonHangCuaToi.aspx?viewId=<%=r["ID_DONHANG"]%>"><%=Ops.H(r["MA_DON_HANG"])%></a></h3><span class="tag"><%=Ops.H(r["TrangThai"])%></span></div>
 <p><%=Ops.H(r["TEN_SAN_PHAM"])%> × <%=r["SO_LUONG"]%></p><p><%=DateLabel(r["Tao"])%> · <%=Ops.H(r["LyDo"])%></p><p class="muted"><%=Ops.H(r["GhiChu"])%></p>
 <%if(refund){%><p class="ph-money"><%=r["TrangThai"].ToString()=="Hoàn tất"?"Đã hoàn":"Giá trị sau giảm"%> · <%=Money(r["net"])%></p><%}%>
 <%if(!customer && !(bool)r["Dong"]){%>
 <label>Phản hồi cho khách hoặc mã biên nhận<input name="answer<%=k%>" maxlength="500" placeholder="Không ghi thông tin ngân hàng nhạy cảm"/></label>
 <%if(r["TrangThai"].ToString()=="Chờ duyệt"){%><button class="primary" name="op" value="accept:<%=k%>">Duyệt tiếp nhận</button>
 <%}else if(admin){%>
 <p class="muted">Hệ thống ghi nhận nghiệp vụ. Nếu hoàn tiền, chuyển tiền cho khách bên ngoài trước khi xác nhận.</p>
 <%if(refund){%><label>Số tiền đã hoàn (đ)<input type="number" min="0" name="amount<%=k%>" placeholder="<%=Convert.ToDecimal(r["net"]).ToString("0")%>"/></label><%}%>
 <label><input type="checkbox" name="restock<%=k%>" value="1"/> Hàng nhận lại đủ điều kiện bán, nhập lại kho</label>
 <label><input type="checkbox" name="confirmed<%=k%>" value="1"/> Đã nhận hàng và <%=refund?"hoàn tiền cho khách":"giao máy thay thế cùng sản phẩm"%></label>
 <button class="primary" name="op" value="finish:<%=k%>">Hoàn tất và cập nhật kho</button>
 <%}else{%><p class="muted">Chờ quản trị viên xác nhận hoàn tất.</p><%}%>
 <button class="danger" name="op" value="reject:<%=k%>">Từ chối</button><%}%></div><%}%>
 <%if(returns.Rows.Count==0){%><div class="empty">Chưa có phiếu đổi trả phù hợp.</div><%}%></div>
 <% } %>
</div></asp:Content>
