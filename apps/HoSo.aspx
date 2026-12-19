<%@ Page Language="C#" MasterPageFile="~/BoCucChung.Master" %>
<%@ Import Namespace="System" %>
<%@ Import Namespace="System.Collections.Generic" %>
<%@ Import Namespace="System.Web" %>
<%@ Import Namespace="PCMComputer" %>

<script runat="server">
    protected UserInfo CurrentUser = null;
    protected string AlertMessage = "";
    protected bool IsAlertSuccess = true;
    protected string ActiveTab = "profile";
    protected List<ShippingAddressInfo> UserAddresses = new List<ShippingAddressInfo>();
    protected ShippingAddressInfo EditAddress = null;

    protected void Page_Load(object sender, EventArgs e)
    {
        CurrentUser = SecurityHelper.GetCurrentUser();
        if (CurrentUser == null)
        {
            Response.Redirect("DangNhap.aspx?returnUrl=HoSo.aspx");
            return;
        }

        if (!string.IsNullOrEmpty(Request.QueryString["tab"]))
        {
            ActiveTab = Request.QueryString["tab"].Trim().ToLower();
        }

        if (IsPostBack)
        {
            string action = Request.Form["profileAction"];
            if (action == "update_info")
            {
                ActiveTab = "profile";
                string fn = (Request.Form["FullName"] ?? "").Trim();
                string em = (Request.Form["Email"] ?? "").Trim();
                string ph = (Request.Form["Phone"] ?? "").Trim();
                string ad = (Request.Form["Address"] ?? "").Trim();

                string err;
                if (DbHelper.UpdateUserProfile(CurrentUser.UserId, fn, em, ph, ad, out err))
                {
                    CurrentUser = DbHelper.GetUserById(CurrentUser.UserId);
                    SecurityHelper.SetCurrentUser(CurrentUser);
                    IsAlertSuccess = true;
                    AlertMessage = "Cập nhật thông tin hồ sơ cá nhân thành công!";
                }
                else
                {
                    IsAlertSuccess = false;
                    AlertMessage = err;
                }
            }
            else if (action == "change_password")
            {
                ActiveTab = "profile";
                string oldPw = Request.Form["OldPassword"] ?? "";
                string newPw = Request.Form["NewPassword"] ?? "";
                string confirmPw = Request.Form["ConfirmNewPassword"] ?? "";

                if (newPw != confirmPw)
                {
                    IsAlertSuccess = false;
                    AlertMessage = "Mật khẩu mới và xác nhận mật khẩu không khớp!";
                }
                else
                {
                    string err;
                    if (DbHelper.ChangePassword(CurrentUser.UserId, oldPw, newPw, out err))
                    {
                        CurrentUser = DbHelper.GetUserById(CurrentUser.UserId);
                        SecurityHelper.SetCurrentUser(CurrentUser);
                        IsAlertSuccess = true;
                        AlertMessage = "Đổi mật khẩu tài khoản thành công!";
                    }
                    else
                    {
                        IsAlertSuccess = false;
                        AlertMessage = err;
                    }
                }
            }
            else if (action == "save_address")
            {
                ActiveTab = "addresses";
                int aid = 0;
                int.TryParse(Request.Form["AddrId"], out aid);
                ShippingAddressInfo addr = new ShippingAddressInfo();
                addr.AddressId = aid;
                addr.UserId = CurrentUser.UserId;
                addr.ReceiverName = (Request.Form["AddrReceiver"] ?? "").Trim();
                addr.Phone = (Request.Form["AddrPhone"] ?? "").Trim();
                addr.Province = (Request.Form["AddrProvince"] ?? "").Trim();
                addr.Ward = (Request.Form["AddrWard"] ?? "").Trim();
                addr.StreetDetail = (Request.Form["AddrStreet"] ?? "").Trim();
                addr.IsDefault = Request.Form["AddrDefault"] == "1";

                string err;
                if (DbHelper.SaveUserAddress(addr, out err))
                {
                    CurrentUser = DbHelper.GetUserById(CurrentUser.UserId);
                    SecurityHelper.SetCurrentUser(CurrentUser);
                    IsAlertSuccess = true;
                    AlertMessage = (aid > 0) ? "Đã cập nhật địa chỉ giao hàng!" : "Đã thêm địa chỉ giao hàng mới!";
                }
                else
                {
                    IsAlertSuccess = false;
                    AlertMessage = err;
                    EditAddress = addr;
                }
            }
            else if (action == "set_default_address")
            {
                ActiveTab = "addresses";
                int aid = 0;
                int.TryParse(Request.Form["addrTargetId"], out aid);
                if (!DbHelper.SetDefaultAddress(aid, CurrentUser.UserId))
                {
                    IsAlertSuccess = false;
                    AlertMessage = "Địa chỉ không còn tồn tại. Vui lòng tải lại danh sách.";
                    UserAddresses = DbHelper.GetUserAddresses(CurrentUser.UserId);
                    return;
                }
                CurrentUser = DbHelper.GetUserById(CurrentUser.UserId);
                SecurityHelper.SetCurrentUser(CurrentUser);
                IsAlertSuccess = true;
                AlertMessage = "Đã đặt địa chỉ giao hàng mặc định!";
            }
            else if (action == "delete_address")
            {
                ActiveTab = "addresses";
                int aid = 0;
                int.TryParse(Request.Form["addrTargetId"], out aid);
                if (!DbHelper.DeleteUserAddress(aid, CurrentUser.UserId))
                {
                    IsAlertSuccess = false;
                    AlertMessage = "Địa chỉ không còn tồn tại. Vui lòng tải lại danh sách.";
                    UserAddresses = DbHelper.GetUserAddresses(CurrentUser.UserId);
                    return;
                }
                CurrentUser = DbHelper.GetUserById(CurrentUser.UserId);
                SecurityHelper.SetCurrentUser(CurrentUser);
                IsAlertSuccess = true;
                AlertMessage = "Đã xóa địa chỉ giao hàng!";
            }
        }

        UserAddresses = DbHelper.GetUserAddresses(CurrentUser.UserId);
        if (!IsPostBack && ActiveTab == "addresses" && !string.IsNullOrEmpty(Request.QueryString["editAddr"]))
        {
            int editId = 0;
            if (int.TryParse(Request.QueryString["editAddr"], out editId))
            {
                EditAddress = DbHelper.GetAddressById(editId, CurrentUser.UserId);
            }
        }
    }
</script>

<asp:Content ID="MainContentPage" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="pcm-page-card">
            <div class="breadcrumb">
                <a href="TrangChu.aspx"><i class="fa-solid fa-house"></i> Trang chủ</a> /
                <span>Quản lý hồ sơ &amp; Địa chỉ</span>
            </div>

            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; margin-bottom:14px;">
                <h1 class="pcm-page-title" style="margin-bottom:0;">
                    <i class="fa-solid fa-id-card"></i> HỒ SƠ CÁ NHÂN &amp; SỔ ĐỊA CHỈ
                </h1>
                <div style="display:flex; gap:10px;">
                    <a href="DonHangCuaToi.aspx" class="btn-pcm btn-pcm-primary">
                        <i class="fa-solid fa-box-open"></i> Đơn hàng của tôi
                    </a>
                    <a href="DangXuat.aspx" class="btn-pcm btn-pcm-danger">
                        <i class="fa-solid fa-right-from-bracket"></i> Đăng xuất
                    </a>
                </div>
            </div>

            <!-- Tabs Hồ sơ / Sổ địa chỉ -->
            <div style="display:flex; gap:8px; flex-wrap:wrap; border-bottom:2px solid #e2e8f0; padding-bottom:12px; margin-bottom:18px;">
                <a href="HoSo.aspx?tab=profile" class="btn-pcm <%= (ActiveTab == "profile" ? "btn-pcm-primary" : "btn-pcm-outline") %>">
                    <i class="fa-solid fa-user-pen"></i> Thông tin tài khoản &amp; Mật khẩu
                </a>
                <a href="HoSo.aspx?tab=addresses" class="btn-pcm <%= (ActiveTab == "addresses" ? "btn-pcm-primary" : "btn-pcm-outline") %>">
                    <i class="fa-solid fa-location-dot"></i> Sổ địa chỉ giao hàng (<%= UserAddresses.Count %>)
                </a>
            </div>

            <% if (!string.IsNullOrEmpty(AlertMessage)) { %>
                <div class="pcm-alert <%= (IsAlertSuccess ? "pcm-alert-success" : "pcm-alert-error") %>">
                    <i class="fa-solid <%= (IsAlertSuccess ? "fa-circle-check" : "fa-triangle-exclamation") %>"></i>
                    <%= HttpUtility.HtmlEncode(AlertMessage) %>
                </div>
            <% } %>

            <input type="hidden" id="profileAction" name="profileAction" value="update_info" />
            <input type="hidden" id="addrTargetId" name="addrTargetId" value="0" />

            <% if (ActiveTab == "addresses") { %>
                <!-- ==================== TAB SỔ ĐỊA CHỈ GIAO HÀNG (API TỈNH THÀNH VN) ==================== -->
                <div style="display:flex; gap:24px; flex-wrap:wrap; align-items:flex-start;">
                    <!-- Form thêm / sửa địa chỉ -->
                    <div style="flex:1; min-width:320px; background:#f8fafc; border:1px solid #cbd5e1; border-radius:12px; padding:20px;">
                        <h3 style="color:#3D52BF; font-size:16.5px; margin-bottom:14px; border-bottom:1px solid #e2e8f0; padding-bottom:10px;">
                            <i class="fa-solid fa-map-location-dot"></i>
                            <%= (EditAddress != null && EditAddress.AddressId > 0 ? "CHỈNH SỬA ĐỊA CHỈ GIAO HÀNG" : "THÊM ĐỊA CHỈ GIAO HÀNG MỚI") %>
                        </h3>

                        <input type="hidden" name="AddrId" value="<%= (EditAddress != null ? EditAddress.AddressId : 0) %>" />

                        <div style="display:flex; gap:12px; flex-wrap:wrap;">
                            <div class="form-group" style="flex:1; min-width:180px;">
                                <label>Họ và tên người nhận <span style="color:red;">*</span></label>
                                <input type="text" name="AddrReceiver" class="form-control"
                                       value="<%= HttpUtility.HtmlAttributeEncode(EditAddress != null ? EditAddress.ReceiverName : CurrentUser.FullName) %>"
                                       placeholder="VD: Nguyễn Văn A" />
                            </div>
                            <div class="form-group" style="width:180px;">
                                <label>Số điện thoại <span style="color:red;">*</span></label>
                                <input type="text" name="AddrPhone" class="form-control"
                                       value="<%= HttpUtility.HtmlAttributeEncode(EditAddress != null ? EditAddress.Phone : CurrentUser.Phone) %>"
                                       placeholder="VD: 0912345678" />
                            </div>
                        </div>

                        <div style="display:flex; gap:12px; flex-wrap:wrap;">
                            <div class="form-group" style="flex:1; min-width:200px;">
                                <label>Tỉnh / Thành phố <span style="color:red;">*</span></label>
                                <select id="addrProvinceSelect" name="AddrProvince" class="form-control"
                                        data-selected="<%= HttpUtility.HtmlAttributeEncode(EditAddress != null ? EditAddress.Province : "") %>">
                                    <option value="">-- Đang tải danh sách Tỉnh/Thành... --</option>
                                </select>
                            </div>
                            <div class="form-group" style="flex:1; min-width:200px;">
                                <label>Phường / Xã <span style="color:red;">*</span></label>
                                <select id="addrWardSelect" name="AddrWard" class="form-control"
                                        data-selected="<%= HttpUtility.HtmlAttributeEncode(EditAddress != null ? EditAddress.Ward : "") %>">
                                    <option value="">-- Chọn Tỉnh/Thành trước --</option>
                                </select>
                            </div>
                        </div>

                        <button type="button" id="manualAddress" class="btn-pcm btn-pcm-outline" style="margin-bottom:12px;">Nhập tỉnh, phường thủ công</button>
                        <div class="form-group">
                            <label>Số nhà, tên đường / hẻm <span style="color:red;">*</span></label>
                            <input type="text" name="AddrStreet" class="form-control"
                                   value="<%= HttpUtility.HtmlAttributeEncode(EditAddress != null ? EditAddress.StreetDetail : "") %>"
                                   placeholder="VD: Số 841, đường Trần Hưng Đạo" />
                        </div>

                        <div class="form-group" style="display:flex; align-items:center; gap:8px;">
                            <input type="checkbox" id="chkAddrDefault" name="AddrDefault" value="1"
                                   <%= (EditAddress != null && EditAddress.IsDefault ? "checked='checked'" : "") %> />
                            <label for="chkAddrDefault" style="margin:0; cursor:pointer; font-weight:600; color:#334155;">
                                Đặt làm địa chỉ giao hàng mặc định
                            </label>
                        </div>

                        <div style="display:flex; gap:10px; flex-wrap:wrap;">
                            <button type="submit" class="btn-pcm btn-pcm-primary" style="height:40px; padding:0 20px;"
                                    onclick="document.getElementById('profileAction').value='save_address';">
                                <i class="fa-solid fa-floppy-disk"></i> LƯU ĐỊA CHỈ
                            </button>
                            <% if (EditAddress != null && EditAddress.AddressId > 0) { %>
                                <a href="HoSo.aspx?tab=addresses" class="btn-pcm btn-pcm-outline">Hủy sửa</a>
                            <% } %>
                        </div>
                    </div>

                    <!-- Danh sách địa chỉ đã lưu -->
                    <div style="flex:1.2; min-width:320px;">
                        <h3 style="color:#0f172a; font-size:16.5px; margin-bottom:12px;">
                            <i class="fa-solid fa-address-book" style="color:#4f46e5;"></i> ĐỊA CHỈ ĐÃ LƯU (<%= UserAddresses.Count %>)
                        </h3>

                        <% if (UserAddresses.Count == 0) { %>
                            <div class="pcm-alert pcm-alert-warning">
                                Bạn chưa lưu địa chỉ giao hàng nào. Hãy thêm địa chỉ ở khung bên cạnh!
                            </div>
                        <% } else { %>
                            <div style="display:flex; flex-direction:column; gap:12px;">
                                <% for (int i = 0; i < UserAddresses.Count; i++) {
                                       ShippingAddressInfo a = UserAddresses[i]; %>
                                    <div style="background:#fff; border:<%= (a.IsDefault ? "2px solid #4f46e5" : "1px solid #cbd5e1") %>; border-radius:10px; padding:14px 16px;">
                                        <div style="display:flex; justify-content:space-between; align-items:flex-start; gap:10px; flex-wrap:wrap;">
                                            <div>
                                                <div style="font-size:14.5px; font-weight:700; color:#0f172a;">
                                                    <%= HttpUtility.HtmlEncode(a.ReceiverName) %>
                                                    <span style="color:#64748b; font-weight:600; margin-left:6px;">| <%= HttpUtility.HtmlEncode(a.Phone) %></span>
                                                    <% if (a.IsDefault) { %>
                                                        <span style="background:#dcfce7; color:#166534; font-size:11px; font-weight:700; padding:2px 8px; border-radius:999px; margin-left:6px;">
                                                            <i class="fa-solid fa-check"></i> Mặc định
                                                        </span>
                                                    <% } %>
                                                </div>
                                                <div style="font-size:13.5px; color:#334155; margin-top:6px;">
                                                    <i class="fa-solid fa-location-dot" style="color:#4f46e5;"></i>
                                                    <%= HttpUtility.HtmlEncode(a.FullAddress) %>
                                                </div>
                                            </div>
                                            <div style="display:flex; gap:6px; align-items:center; flex-wrap:wrap;">
                                                <% if (!a.IsDefault) { %>
                                                    <button type="submit" class="btn-pcm btn-pcm-outline" style="height:30px; padding:0 10px; font-size:12px; border-color:#4f46e5; color:#4f46e5;"
                                                            onclick="document.getElementById('profileAction').value='set_default_address';document.getElementById('addrTargetId').value='<%= a.AddressId %>';">
                                                        <i class="fa-solid fa-star"></i> Đặt mặc định
                                                    </button>
                                                <% } %>
                                                <a href="HoSo.aspx?tab=addresses&editAddr=<%= a.AddressId %>" class="btn-pcm btn-pcm-outline" style="height:30px; padding:0 10px; font-size:12px;">
                                                    <i class="fa-solid fa-pen"></i> Sửa
                                                </a>
                                                <button type="submit" class="btn-pcm btn-pcm-danger" style="height:30px; padding:0 10px; font-size:12px;"
                                                        onclick="if(confirm('Xác nhận xóa địa chỉ này?')){document.getElementById('profileAction').value='delete_address';document.getElementById('addrTargetId').value='<%= a.AddressId %>';return true;}return false;">
                                                    <i class="fa-solid fa-trash"></i> Xóa
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                </div>

                <script>
                    (function () {
                        var provSel = document.getElementById("addrProvinceSelect");
                        var wardSel = document.getElementById("addrWardSelect");
                        if (!provSel || !wardSel) return;

                        var preProv = provSel.getAttribute("data-selected") || "";
                        var preWard = wardSel.getAttribute("data-selected") || "";

                        var generation = 0;
                        function manual() {
                            if (!provSel.parentNode) return;
                            generation++;
                            [provSel, wardSel].forEach(function (sel) {
                                var input = document.createElement("input");
                                input.className = sel.className;
                                input.name = sel.name;
                                input.maxLength = 100;
                                input.value = sel.value || sel.getAttribute("data-selected") || "";
                                input.placeholder = "Nhập thủ công";
                                sel.parentNode.replaceChild(input, sel);
                            });
                        }
                        function getList(url) {
                            return fetch(url).then(function (r) {
                                if (!r.ok) throw Error("Không tải được địa chỉ");
                                return r.json();
                            });
                        }
                        function loadWards(code, selected) {
                            var current = ++generation;
                            wardSel.options.length = 0;
                            wardSel.add(new Option(code ? "Đang tải..." : "Chọn Tỉnh/Thành trước", ""));
                            if (!code) return;
                            getList("https://provinces.open-api.vn/api/v2/p/" + encodeURIComponent(code) + "?depth=2")
                                .then(function (data) {
                                    if (current !== generation) return;
                                    if (!data.wards || !data.wards.length) return manual();
                                    wardSel.options[0].text = "Chọn Phường / Xã";
                                    data.wards.forEach(function (w) {
                                        wardSel.add(new Option(w.name, w.name, false, w.name === selected));
                                    });
                                    if (selected && !wardSel.value) manual();
                                }).catch(function () { if (current === generation) manual(); });
                        }
                        document.getElementById("manualAddress").onclick = manual;
                        getList("https://provinces.open-api.vn/api/v2/?depth=1")
                            .then(function (list) {
                                if (!list.length || !provSel.parentNode) return manual();
                                provSel.options[0].text = "Chọn Tỉnh / Thành phố";
                                list.forEach(function (p) {
                                    var opt = new Option(p.name, p.name, false, p.name === preProv);
                                    opt.setAttribute("data-code", p.code);
                                    provSel.add(opt);
                                });
                                if (preProv && !provSel.value) return manual();
                                if (preProv) loadWards(provSel.options[provSel.selectedIndex].getAttribute("data-code"), preWard);
                            }).catch(manual);
                        provSel.addEventListener("change", function () {
                            wardSel.removeAttribute("data-selected");
                            loadWards(provSel.options[provSel.selectedIndex].getAttribute("data-code"), "");
                        });
                    })();
                </script>
            <% } else { %>
                <!-- ==================== TAB THÔNG TIN TÀI KHOẢN & ĐỔI MẬT KHẨU ==================== -->
                <div style="display:flex; gap:30px; flex-wrap:wrap; margin-top:10px;">
                    <div style="flex:1.1; min-width:300px; background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:20px;">
                        <h3 style="color:#3D52BF; font-size:17px; margin-bottom:16px; border-bottom:1px solid #e2e8f0; padding-bottom:10px;">
                            <i class="fa-solid fa-user-pen"></i> THÔNG TIN TÀI KHOẢN
                        </h3>

                        <div class="form-group">
                            <label>Tên đăng nhập &amp; Vai trò phân quyền</label>
                            <input type="text" class="form-control" disabled="disabled"
                                   style="background:#e2e8f0; color:#475569; font-weight:700;"
                                   value="<%= HttpUtility.HtmlAttributeEncode(CurrentUser.Username + " (" + SecurityHelper.GetRoleLabel(CurrentUser.Role) + ")") %>" />
                        </div>

                        <div class="form-group">
                            <label>Họ và tên <span style="color:red;">*</span></label>
                            <input type="text" name="FullName" class="form-control"
                                   value="<%= HttpUtility.HtmlAttributeEncode(CurrentUser.FullName) %>" />
                        </div>

                        <div class="form-group">
                            <label>Địa chỉ Email <span style="color:red;">*</span></label>
                            <input type="text" name="Email" class="form-control"
                                   value="<%= HttpUtility.HtmlAttributeEncode(CurrentUser.Email) %>" />
                        </div>

                        <div class="form-group">
                            <label>Số điện thoại <span style="color:red;">*</span></label>
                            <input type="text" name="Phone" class="form-control"
                                   value="<%= HttpUtility.HtmlAttributeEncode(CurrentUser.Phone) %>" />
                        </div>

                        <div class="form-group">
                            <label>Địa chỉ giao hàng mặc định (<a href="HoSo.aspx?tab=addresses" style="color:#4f46e5;">Quản lý nhiều địa chỉ &rarr;</a>)</label>
                            <input type="text" name="Address" class="form-control" <%= UserAddresses.Count > 0 ? "readonly" : "" %>
                                   value="<%= HttpUtility.HtmlAttributeEncode(CurrentUser.Address) %>" />
                        </div>

                        <button type="submit" class="btn-pcm btn-pcm-primary" style="height:42px; padding:0 24px;"
                                onclick="document.getElementById('profileAction').value='update_info';">
                            <i class="fa-solid fa-floppy-disk"></i> LƯU THAY ĐỔI HỒ SƠ
                        </button>
                    </div>

                    <div style="flex:1; min-width:300px; background:#fff; border:1px solid #e2e8f0; border-radius:10px; padding:20px;">
                        <h3 style="color:#3D52BF; font-size:17px; margin-bottom:16px; border-bottom:1px solid #e2e8f0; padding-bottom:10px;">
                            <i class="fa-solid fa-key"></i> ĐỔI MẬT KHẨU BẢO MẬT
                        </h3>

                        <div class="form-group">
                            <label>Mật khẩu hiện tại <span style="color:red;">*</span></label>
                            <input type="password" name="OldPassword" class="form-control"
                                   placeholder="Nhập mật khẩu đang sử dụng" />
                        </div>

                        <div class="form-group">
                            <label>Mật khẩu mới (tối thiểu 6 ký tự) <span style="color:red;">*</span></label>
                            <input type="password" name="NewPassword" class="form-control"
                                   placeholder="Nhập mật khẩu mới" />
                        </div>

                        <div class="form-group">
                            <label>Xác nhận mật khẩu mới <span style="color:red;">*</span></label>
                            <input type="password" name="ConfirmNewPassword" class="form-control"
                                   placeholder="Nhập lại mật khẩu mới" />
                        </div>

                        <button type="submit" class="btn-pcm btn-pcm-danger" style="height:42px; padding:0 24px;"
                                onclick="document.getElementById('profileAction').value='change_password';">
                            <i class="fa-solid fa-shield-halved"></i> CẬP NHẬT MẬT KHẨU
                        </button>
                    </div>
                </div>
            <% } %>
        </div>
    </div>
</asp:Content>
