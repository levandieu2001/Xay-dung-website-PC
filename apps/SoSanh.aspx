<%@ Page Language="C#" MasterPageFile="~/BoCucChung.Master" %>
<%@ Import Namespace="System" %>
<%@ Import Namespace="System.Collections.Generic" %>
<%@ Import Namespace="System.Web" %>
<%@ Import Namespace="PCMComputer" %>

<script runat="server">
    protected ProductInfo Prod1 = null;
    protected ProductInfo Prod2 = null;
    protected List<ProductInfo> AllProducts = new List<ProductInfo>();
    protected List<string> SpecKeys = new List<string>();
    protected Dictionary<string, string> Specs1 = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    protected Dictionary<string, string> Specs2 = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

    protected void Page_Load(object sender, EventArgs e)
    {
        AllProducts = DbHelper.SearchProducts(null, "", "", "", "popular", false);

        int id1 = 0, id2 = 0;
        int.TryParse(Request.QueryString["id1"], out id1);
        int.TryParse(Request.QueryString["id2"], out id2);

        if (id1 > 0) Prod1 = DbHelper.GetProductById(id1);
        if (id2 > 0) Prod2 = DbHelper.GetProductById(id2);

        if (Prod1 == null && AllProducts.Count >= 1) Prod1 = AllProducts[0];
        if (Prod2 == null && AllProducts.Count >= 2) Prod2 = AllProducts[1];

        ParseSpecs(Prod1 != null ? Prod1.Specifications : "", Specs1);
        ParseSpecs(Prod2 != null ? Prod2.Specifications : "", Specs2);
    }

    private void ParseSpecs(string raw, Dictionary<string, string> target)
    {
        if (string.IsNullOrWhiteSpace(raw)) return;
        string[] parts = raw.Split(new char[] { '|' }, StringSplitOptions.RemoveEmptyEntries);
        for (int i = 0; i < parts.Length; i++)
        {
            string item = parts[i].Trim();
            if (string.IsNullOrEmpty(item)) continue;
            int colon = item.IndexOf(':');
            string k, v;
            if (colon > 0)
            {
                k = item.Substring(0, colon).Trim();
                v = item.Substring(colon + 1).Trim();
            }
            else
            {
                k = "Thông số " + (i + 1);
                v = item;
            }
            if (!target.ContainsKey(k)) target[k] = v;
            if (!SpecKeys.Contains(k)) SpecKeys.Add(k);
        }
    }

    protected string GetSpec(Dictionary<string, string> dict, string key)
    {
        string val;
        return dict.TryGetValue(key, out val) && !string.IsNullOrEmpty(val) ? HttpUtility.HtmlEncode(val) : "<span style='color:#94a3b8;'>—</span>";
    }
</script>

<asp:Content ID="MainContentPage" ContentPlaceHolderID="MainContent" runat="server">
<div class="container">
    <div class="pcm-page-card">
        <div class="breadcrumb">
            <a href="TrangChu.aspx"><i class="fa-solid fa-house"></i> Trang chủ</a> /
            <a href="SanPham.aspx">Sản phẩm</a> /
            <span>So sánh 2 sản phẩm</span>
        </div>

        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom:14px;">
            <div>
                <h1 class="pcm-page-title" style="margin-bottom:4px;">
                    <i class="fa-solid fa-scale-balanced" style="color:#4f46e5;"></i> SO SÁNH CHI TIẾT 2 SẢN PHẨM
                </h1>
                <p style="font-size:13px; color:#64748b;">Đặt 2 sản phẩm cạnh nhau để so sánh giá bán, cấu hình và ưu đãi</p>
            </div>
            <a href="SanPham.aspx" class="btn-pcm btn-pcm-outline">
                <i class="fa-solid fa-arrow-left"></i> Quay lại danh sách
            </a>
        </div>

        <!-- Bộ chọn nhanh đổi sản phẩm -->
        <div class="filter-bar" style="margin-bottom:16px;">
            <div class="filter-group" style="flex:1; min-width:260px;">
                <label>Sản phẩm 1</label>
                <select id="cmpSel1" class="filter-control" onchange="reloadCompare();">
                    <% for (int i = 0; i < AllProducts.Count; i++) {
                           ProductInfo p = AllProducts[i]; %>
                        <option value="<%= p.ProductId %>" <%= (Prod1 != null && p.ProductId == Prod1.ProductId ? "selected='selected'" : "") %>>
                            [<%= HttpUtility.HtmlEncode(p.ProductCode) %>] <%= HttpUtility.HtmlEncode(p.ProductName) %> — <%= SecurityHelper.FormatCurrency(p.Price) %>
                        </option>
                    <% } %>
                </select>
            </div>
            <div class="filter-group" style="flex:1; min-width:260px;">
                <label>Sản phẩm 2</label>
                <select id="cmpSel2" class="filter-control" onchange="reloadCompare();">
                    <% for (int i = 0; i < AllProducts.Count; i++) {
                           ProductInfo p = AllProducts[i]; %>
                        <option value="<%= p.ProductId %>" <%= (Prod2 != null && p.ProductId == Prod2.ProductId ? "selected='selected'" : "") %>>
                            [<%= HttpUtility.HtmlEncode(p.ProductCode) %>] <%= HttpUtility.HtmlEncode(p.ProductName) %> — <%= SecurityHelper.FormatCurrency(p.Price) %>
                        </option>
                    <% } %>
                </select>
            </div>
        </div>

        <% if (Prod1 != null && Prod2 != null) { %>
        <div class="compare-table-wrap">
            <table class="compare-table">
                <tbody>
                    <tr>
                        <th>Sản phẩm</th>
                        <td style="text-align:center;">
                            <a href="ChiTietSanPham.aspx?id=<%= Prod1.ProductId %>" style="display:block; text-decoration:none; color:inherit;">
                                <img src="<%= HttpUtility.HtmlEncode(Prod1.ImageUrl) %>" alt="<%= HttpUtility.HtmlEncode(Prod1.ProductName) %>" style="width:170px; height:170px; object-fit:contain; margin:0 auto 10px; display:block;" />
                                <strong style="font-size:15px; color:#0f172a; display:block;"><%= HttpUtility.HtmlEncode(Prod1.ProductName) %></strong>
                            </a>
                        </td>
                        <td style="text-align:center;">
                            <a href="ChiTietSanPham.aspx?id=<%= Prod2.ProductId %>" style="display:block; text-decoration:none; color:inherit;">
                                <img src="<%= HttpUtility.HtmlEncode(Prod2.ImageUrl) %>" alt="<%= HttpUtility.HtmlEncode(Prod2.ProductName) %>" style="width:170px; height:170px; object-fit:contain; margin:0 auto 10px; display:block;" />
                                <strong style="font-size:15px; color:#0f172a; display:block;"><%= HttpUtility.HtmlEncode(Prod2.ProductName) %></strong>
                            </a>
                        </td>
                    </tr>
                    <tr>
                        <th>Giá bán</th>
                        <td>
                            <strong style="font-size:18px; color:#cb1c21;"><%= SecurityHelper.FormatCurrency(Prod1.Price) %></strong>
                            <% if (Prod1.Price < Prod2.Price) { %>
                                <span class="compare-win-badge"><i class="fa-solid fa-tag"></i> Rẻ hơn <%= SecurityHelper.FormatCurrency(Prod2.Price - Prod1.Price) %></span>
                            <% } %>
                            <% if (Prod1.OldPrice > Prod1.Price) { %>
                                <div style="font-size:12.5px; color:#64748b; text-decoration:line-through; margin-top:2px;"><%= SecurityHelper.FormatCurrency(Prod1.OldPrice) %></div>
                            <% } %>
                        </td>
                        <td>
                            <strong style="font-size:18px; color:#cb1c21;"><%= SecurityHelper.FormatCurrency(Prod2.Price) %></strong>
                            <% if (Prod2.Price < Prod1.Price) { %>
                                <span class="compare-win-badge"><i class="fa-solid fa-tag"></i> Rẻ hơn <%= SecurityHelper.FormatCurrency(Prod1.Price - Prod2.Price) %></span>
                            <% } %>
                            <% if (Prod2.OldPrice > Prod2.Price) { %>
                                <div style="font-size:12.5px; color:#64748b; text-decoration:line-through; margin-top:2px;"><%= SecurityHelper.FormatCurrency(Prod2.OldPrice) %></div>
                            <% } %>
                        </td>
                    </tr>
                    <tr>
                        <th>Thương hiệu / Mã SP</th>
                        <td><b><%= HttpUtility.HtmlEncode(Prod1.Brand) %></b> — Mã: <code><%= HttpUtility.HtmlEncode(Prod1.ProductCode) %></code></td>
                        <td><b><%= HttpUtility.HtmlEncode(Prod2.Brand) %></b> — Mã: <code><%= HttpUtility.HtmlEncode(Prod2.ProductCode) %></code></td>
                    </tr>
                    <tr>
                        <th>Bảo hành</th>
                        <td>
                            <%= Prod1.WarrantyMonths %> tháng
                            <% if (Prod1.WarrantyMonths > Prod2.WarrantyMonths) { %>
                                <span class="compare-win-badge"><i class="fa-solid fa-shield-halved"></i> Lâu hơn</span>
                            <% } %>
                        </td>
                        <td>
                            <%= Prod2.WarrantyMonths %> tháng
                            <% if (Prod2.WarrantyMonths > Prod1.WarrantyMonths) { %>
                                <span class="compare-win-badge"><i class="fa-solid fa-shield-halved"></i> Lâu hơn</span>
                            <% } %>
                        </td>
                    </tr>
                    <tr>
                        <th>Tồn kho &amp; Đã bán</th>
                        <td>
                            Kho: <b><%= Prod1.StockQuantity %></b> SP | Đã bán: <b><%= Prod1.SoldCount %></b>
                            <% if (Prod1.SoldCount > Prod2.SoldCount) { %>
                                <span class="compare-win-badge"><i class="fa-solid fa-fire"></i> Bán chạy hơn</span>
                            <% } %>
                        </td>
                        <td>
                            Kho: <b><%= Prod2.StockQuantity %></b> SP | Đã bán: <b><%= Prod2.SoldCount %></b>
                            <% if (Prod2.SoldCount > Prod1.SoldCount) { %>
                                <span class="compare-win-badge"><i class="fa-solid fa-fire"></i> Bán chạy hơn</span>
                            <% } %>
                        </td>
                    </tr>

                    <% for (int k = 0; k < SpecKeys.Count; k++) {
                           string sk = SpecKeys[k]; %>
                        <tr>
                            <th><%= HttpUtility.HtmlEncode(sk) %></th>
                            <td><%= GetSpec(Specs1, sk) %></td>
                            <td><%= GetSpec(Specs2, sk) %></td>
                        </tr>
                    <% } %>

                    <tr>
                        <th>Mô tả nổi bật</th>
                        <td><%= HttpUtility.HtmlEncode(Prod1.Description) %></td>
                        <td><%= HttpUtility.HtmlEncode(Prod2.Description) %></td>
                    </tr>
                    <tr>
                        <th>Mua ngay</th>
                        <td>
                            <div style="display:flex; gap:8px; flex-wrap:wrap;">
                                <a href="ThanhToan.aspx?buyId=<%= Prod1.ProductId %>" class="btn-pcm btn-pcm-primary" style="background:#cb1c21; border-color:#cb1c21;">
                                    <i class="fa-solid fa-bolt"></i> Đặt hàng ngay
                                </a>
                                <button type="button" class="btn-pcm btn-pcm-outline" onclick="addToCartAjax(<%= Prod1.ProductId %>, 1, event);">
                                    <i class="fa-solid fa-cart-plus"></i> Thêm giỏ hàng
                                </button>
                            </div>
                        </td>
                        <td>
                            <div style="display:flex; gap:8px; flex-wrap:wrap;">
                                <a href="ThanhToan.aspx?buyId=<%= Prod2.ProductId %>" class="btn-pcm btn-pcm-primary" style="background:#cb1c21; border-color:#cb1c21;">
                                    <i class="fa-solid fa-bolt"></i> Đặt hàng ngay
                                </a>
                                <button type="button" class="btn-pcm btn-pcm-outline" onclick="addToCartAjax(<%= Prod2.ProductId %>, 1, event);">
                                    <i class="fa-solid fa-cart-plus"></i> Thêm giỏ hàng
                                </button>
                            </div>
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</div>
<script>
    function reloadCompare() {
        var i1 = document.getElementById("cmpSel1").value;
        var i2 = document.getElementById("cmpSel2").value;
        window.location.href = "SoSanh.aspx?id1=" + encodeURIComponent(i1) + "&id2=" + encodeURIComponent(i2);
    }
</script>
</asp:Content>
