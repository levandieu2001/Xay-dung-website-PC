using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace PCMComputer
{
    public static class DbHelper
    {
        public static string ConnectionString
        {
            get
            {
                ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["PCMComputerDB"];
                if (cs != null && !string.IsNullOrEmpty(cs.ConnectionString))
                    return cs.ConnectionString;
                return @"Server=.\SQLEXPRESS;Database=PCMComputerDB;Integrated Security=True;MultipleActiveResultSets=True";
            }
        }

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        // ====================================================================
        // 1. TÀI KHOẢN VÀ XÁC THỰC (UC01, UC02, UC12, UC15)
        // ====================================================================
        public static UserInfo AuthenticateUser(string usernameOrEmail, string password, out string errorMsg)
        {
            errorMsg = "";
            if (string.IsNullOrWhiteSpace(usernameOrEmail) || string.IsNullOrWhiteSpace(password))
            {
                errorMsg = "Vui lòng nhập đầy đủ Tên đăng nhập/Email và Mật khẩu.";
                return null;
            }

            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT ID_TAIKHOAN, TEN_DANG_NHAP, MA_BAM_MAT_KHAU, HO_TEN, THU_DIEN_TU, SO_DIEN_THOAI, DIA_CHI, VAI_TRO, BI_KHOA, NGAY_TAO
                               FROM dbo.TAIKHOAN
                               WHERE (TEN_DANG_NHAP = @u OR THU_DIEN_TU = @u)";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@u", usernameOrEmail.Trim());
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            errorMsg = "Thông tin đăng nhập không chính xác.";
                            return null;
                        }

                        UserInfo user = MapUser(r);
                        if (!SecurityHelper.VerifyPassword(password.Trim(), user.PasswordHash))
                        {
                            errorMsg = "Thông tin đăng nhập không chính xác.";
                            return null;
                        }

                        if (user.IsLocked)
                        {
                            errorMsg = "Tài khoản của bạn đã bị Quản trị viên khóa. Vui lòng liên hệ quản trị viên để được hỗ trợ.";
                            return null;
                        }

                        return user;
                    }
                }
            }
        }

        private static bool ValidProfile(string username, string fullName, string email, string phone, string address, out string error)
        {
            error = "";
            if (username.Length > 50 || fullName.Length > 100 || email.Length > 100 || (address ?? "").Length > 255)
                error = "Tên đăng nhập tối đa 50 ký tự, họ tên và email 100 ký tự, địa chỉ 255 ký tự.";
            else if (!email.Contains("@") || !email.Contains("."))
                error = "Email không hợp lệ.";
            else if (!SecurityHelper.IsAccountPhoneValid(phone))
                error = SecurityHelper.AccountPhoneHint;
            return error == "";
        }

        public static UserInfo RegisterCustomer(string username, string password, string fullName, string email, string phone, string address, out string errorMsg)
        {
            errorMsg = "";
            if (string.IsNullOrWhiteSpace(fullName) || string.IsNullOrWhiteSpace(username) ||
                string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(phone) || string.IsNullOrWhiteSpace(password))
            {
                errorMsg = "Vui lòng nhập đầy đủ các trường thông tin bắt buộc.";
                return null;
            }

            if (password.Trim().Length < 6)
            {
                errorMsg = "Mật khẩu phải có độ dài tối thiểu từ 6 ký tự trở lên.";
                return null;
            }

            if (!email.Contains("@") || !email.Contains("."))
            {
                errorMsg = "Định dạng Email không hợp lệ (Ví dụ: khachhang@gmail.com).";
                return null;
            }

            if (!ValidProfile(username, fullName, email, phone, address, out errorMsg)) return null;
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string checkSql = "SELECT COUNT(*) FROM dbo.TAIKHOAN WHERE TEN_DANG_NHAP = @u OR THU_DIEN_TU = @e OR SO_DIEN_THOAI = @p";
                using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                {
                    checkCmd.Parameters.AddWithValue("@u", username.Trim());
                    checkCmd.Parameters.AddWithValue("@e", email.Trim());
                    checkCmd.Parameters.AddWithValue("@p", phone.Trim());
                    int count = Convert.ToInt32(checkCmd.ExecuteScalar());
                    if (count > 0)
                    {
                        errorMsg = "Tài khoản đã được sử dụng (Tên đăng nhập, Email hoặc Số điện thoại đã tồn tại).";
                        return null;
                    }
                }

                string hash = SecurityHelper.HashPassword(password.Trim());
                string insertSql = @"INSERT INTO dbo.TAIKHOAN (TEN_DANG_NHAP, MA_BAM_MAT_KHAU, HO_TEN, THU_DIEN_TU, SO_DIEN_THOAI, DIA_CHI, VAI_TRO, BI_KHOA)
                                     VALUES (@u, @pw, @fn, @e, @ph, @ad, 'Customer', 0);
                                     SELECT SCOPE_IDENTITY();";
                using (SqlCommand cmd = new SqlCommand(insertSql, conn))
                {
                    cmd.Parameters.AddWithValue("@u", username.Trim());
                    cmd.Parameters.AddWithValue("@pw", hash);
                    cmd.Parameters.AddWithValue("@fn", fullName.Trim());
                    cmd.Parameters.AddWithValue("@e", email.Trim());
                    cmd.Parameters.AddWithValue("@ph", phone.Trim());
                    cmd.Parameters.AddWithValue("@ad", (object)(address ?? "").Trim());
                    int newId = Convert.ToInt32(cmd.ExecuteScalar());
                    return GetUserById(newId);
                }
            }
        }

        public static UserInfo GetUserById(int userId)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = "SELECT ID_TAIKHOAN, TEN_DANG_NHAP, MA_BAM_MAT_KHAU, HO_TEN, THU_DIEN_TU, SO_DIEN_THOAI, DIA_CHI, VAI_TRO, BI_KHOA, NGAY_TAO FROM dbo.TAIKHOAN WHERE ID_TAIKHOAN = @id";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@id", userId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                            return MapUser(r);
                    }
                }
            }
            return null;
        }

        public static bool UpdateUserProfile(int userId, string fullName, string email, string phone, string address, out string errorMsg)
        {
            errorMsg = "";
            if (string.IsNullOrWhiteSpace(fullName) || string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(phone))
            {
                errorMsg = "Họ tên, Email và Số điện thoại không được để trống.";
                return false;
            }

            if (!ValidProfile("", fullName, email, phone, address, out errorMsg)) return false;
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string checkSql = "SELECT COUNT(*) FROM dbo.TAIKHOAN WHERE (THU_DIEN_TU = @e OR SO_DIEN_THOAI = @p) AND ID_TAIKHOAN <> @id";
                using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                {
                    checkCmd.Parameters.AddWithValue("@e", email.Trim());
                    checkCmd.Parameters.AddWithValue("@id", userId);
                    checkCmd.Parameters.AddWithValue("@p", phone.Trim());
                    if (Convert.ToInt32(checkCmd.ExecuteScalar()) > 0)
                    {
                        errorMsg = "Email hoặc số điện thoại này đã được sử dụng bởi một tài khoản khác.";
                        return false;
                    }
                }

                string sql = "UPDATE dbo.TAIKHOAN SET HO_TEN = @fn, THU_DIEN_TU = @e, SO_DIEN_THOAI = @ph, DIA_CHI = CASE WHEN EXISTS (SELECT 1 FROM dbo.DIACHIGIAOHANG WHERE ID_TAIKHOAN=@id AND LA_MAC_DINH=1) THEN DIA_CHI ELSE @ad END WHERE ID_TAIKHOAN = @id";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@fn", fullName.Trim());
                    cmd.Parameters.AddWithValue("@e", email.Trim());
                    cmd.Parameters.AddWithValue("@ph", phone.Trim());
                    cmd.Parameters.AddWithValue("@ad", (address ?? "").Trim());
                    cmd.Parameters.AddWithValue("@id", userId);
                    cmd.ExecuteNonQuery();
                }
            }
            return true;
        }

        public static bool ChangePassword(int userId, string oldPassword, string newPassword, out string errorMsg)
        {
            errorMsg = "";
            if (string.IsNullOrWhiteSpace(oldPassword) || string.IsNullOrWhiteSpace(newPassword))
            {
                errorMsg = "Vui lòng nhập mật khẩu hiện tại và mật khẩu mới.";
                return false;
            }

            if (newPassword.Trim().Length < 6)
            {
                errorMsg = "Mật khẩu mới phải có độ dài tối thiểu 6 ký tự.";
                return false;
            }

            UserInfo u = GetUserById(userId);
            if (u == null)
            {
                errorMsg = "Không tìm thấy tài khoản người dùng.";
                return false;
            }

            if (!SecurityHelper.VerifyPassword(oldPassword.Trim(), u.PasswordHash))
            {
                errorMsg = "Mật khẩu hiện tại không chính xác.";
                return false;
            }

            string newHash = SecurityHelper.HashPassword(newPassword.Trim());
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlCommand cmd = new SqlCommand("UPDATE dbo.TAIKHOAN SET MA_BAM_MAT_KHAU = @pw WHERE ID_TAIKHOAN = @id", conn))
                {
                    cmd.Parameters.AddWithValue("@pw", newHash);
                    cmd.Parameters.AddWithValue("@id", userId);
                    cmd.ExecuteNonQuery();
                }
            }
            return true;
        }

        public static List<UserInfo> GetAllUsers(string roleFilter, string keyword)
        {
            List<UserInfo> list = new List<UserInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT ID_TAIKHOAN, TEN_DANG_NHAP, MA_BAM_MAT_KHAU, HO_TEN, THU_DIEN_TU, SO_DIEN_THOAI, DIA_CHI, VAI_TRO, BI_KHOA, NGAY_TAO
                               FROM dbo.TAIKHOAN WHERE 1=1";
                if (!string.IsNullOrWhiteSpace(roleFilter))
                    sql += " AND VAI_TRO = @role";
                if (!string.IsNullOrWhiteSpace(keyword))
                    sql += " AND (TEN_DANG_NHAP LIKE @kw OR HO_TEN LIKE @kw OR THU_DIEN_TU LIKE @kw OR SO_DIEN_THOAI LIKE @kw)";
                sql += " ORDER BY CASE VAI_TRO WHEN 'Admin' THEN 1 WHEN 'Staff' THEN 2 ELSE 3 END, ID_TAIKHOAN ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    if (!string.IsNullOrWhiteSpace(roleFilter))
                        cmd.Parameters.AddWithValue("@role", roleFilter.Trim());
                    if (!string.IsNullOrWhiteSpace(keyword))
                        cmd.Parameters.AddWithValue("@kw", "%" + keyword.Trim() + "%");

                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            list.Add(MapUser(r));
                        }
                    }
                }
            }
            return list;
        }

        public static bool AdminCreateUser(string username, string password, string fullName, string email, string phone, string address, string role, out string errorMsg)
        {
            errorMsg = "";
            if (string.IsNullOrWhiteSpace(username) || string.IsNullOrWhiteSpace(password) ||
                string.IsNullOrWhiteSpace(fullName) || string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(phone))
            {
                errorMsg = "Vui lòng nhập đầy đủ Tên đăng nhập, Mật khẩu, Họ tên, Email và Số điện thoại.";
                return false;
            }

            if (password.Trim().Length < 6)
            {
                errorMsg = "Mật khẩu phải từ 6 ký tự trở lên.";
                return false;
            }

            if (!ValidProfile(username, fullName, email, phone, address, out errorMsg)) return false;
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlCommand chk = new SqlCommand("SELECT COUNT(*) FROM dbo.TAIKHOAN WHERE TEN_DANG_NHAP = @u OR THU_DIEN_TU = @e OR SO_DIEN_THOAI = @p", conn))
                {
                    chk.Parameters.AddWithValue("@u", username.Trim());
                    chk.Parameters.AddWithValue("@e", email.Trim());
                    chk.Parameters.AddWithValue("@p", phone.Trim());
                    if (Convert.ToInt32(chk.ExecuteScalar()) > 0)
                    {
                        errorMsg = "Tên đăng nhập, email hoặc số điện thoại đã tồn tại trong hệ thống.";
                        return false;
                    }
                }

                string validRole = (role == "Admin" || role == "Staff") ? role : "Customer";
                string sql = @"INSERT INTO dbo.TAIKHOAN (TEN_DANG_NHAP, MA_BAM_MAT_KHAU, HO_TEN, THU_DIEN_TU, SO_DIEN_THOAI, DIA_CHI, VAI_TRO, BI_KHOA)
                               VALUES (@u, @pw, @fn, @e, @ph, @ad, @r, 0)";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@u", username.Trim());
                    cmd.Parameters.AddWithValue("@pw", SecurityHelper.HashPassword(password.Trim()));
                    cmd.Parameters.AddWithValue("@fn", fullName.Trim());
                    cmd.Parameters.AddWithValue("@e", email.Trim());
                    cmd.Parameters.AddWithValue("@ph", phone.Trim());
                    cmd.Parameters.AddWithValue("@ad", (address ?? "").Trim());
                    cmd.Parameters.AddWithValue("@r", validRole);
                    cmd.ExecuteNonQuery();
                }
            }
            return true;
        }

        public static bool AdminUpdateUserRoleAndLock(int currentAdminId, int targetUserId, string newRole, bool isLocked, out string errorMsg)
        {
            errorMsg = "";
            // Ngoại lệ UC12: Không cho phép Admin tự khóa hoặc tự hạ quyền tài khoản của chính mình
            if (currentAdminId == targetUserId)
            {
                if (isLocked || !string.Equals(newRole, "Admin", StringComparison.OrdinalIgnoreCase))
                {
                    errorMsg = "Không thể tự khóa hoặc hạ quyền chính tài khoản Quản trị viên đang đăng nhập hiện tại!";
                    return false;
                }
            }

            string validRole = (newRole == "Admin" || newRole == "Staff") ? newRole : "Customer";
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlCommand cmd = new SqlCommand("UPDATE dbo.TAIKHOAN SET VAI_TRO = @r, BI_KHOA = @l WHERE ID_TAIKHOAN = @id", conn))
                {
                    cmd.Parameters.AddWithValue("@r", validRole);
                    cmd.Parameters.AddWithValue("@l", isLocked);
                    cmd.Parameters.AddWithValue("@id", targetUserId);
                    cmd.ExecuteNonQuery();
                }
            }
            return true;
        }

        private static UserInfo MapUser(SqlDataReader r)
        {
            UserInfo u = new UserInfo();
            u.UserId = Convert.ToInt32(r["ID_TAIKHOAN"]);
            u.Username = Convert.ToString(r["TEN_DANG_NHAP"]);
            u.PasswordHash = Convert.ToString(r["MA_BAM_MAT_KHAU"]);
            u.FullName = Convert.ToString(r["HO_TEN"]);
            u.Email = Convert.ToString(r["THU_DIEN_TU"]);
            u.Phone = Convert.ToString(r["SO_DIEN_THOAI"]);
            u.Address = r["DIA_CHI"] != DBNull.Value ? Convert.ToString(r["DIA_CHI"]) : "";
            u.Role = Convert.ToString(r["VAI_TRO"]);
            u.IsLocked = Convert.ToBoolean(r["BI_KHOA"]);
            u.CreatedAt = Convert.ToDateTime(r["NGAY_TAO"]);
            return u;
        }

        // ====================================================================
        // 2. DANH MỤC (UC03, UC10)
        // ====================================================================
        public static List<CategoryInfo> GetCategories(bool activeOnly)
        {
            List<CategoryInfo> list = new List<CategoryInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT c.ID_DANHMUC, c.TEN_DANH_MUC, c.TEN_RUT_GON, c.DUONG_DAN_TRANG, c.DUONG_DAN_BIEU_TUONG, c.MO_TA, c.THU_TU_HIEN_THI, c.DANG_HOAT_DONG,
                                      (SELECT COUNT(*) FROM dbo.SANPHAM p WHERE p.ID_DANHMUC = c.ID_DANHMUC AND p.TRANG_THAI = N'Đang kinh doanh') AS ProductCount
                               FROM dbo.DANHMUC c";
                if (activeOnly)
                    sql += " WHERE c.DANG_HOAT_DONG = 1";
                sql += " ORDER BY c.THU_TU_HIEN_THI ASC, c.ID_DANHMUC ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            list.Add(MapCategory(r));
                        }
                    }
                }
            }
            return list;
        }

        public static CategoryInfo GetCategoryById(int categoryId)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT c.ID_DANHMUC, c.TEN_DANH_MUC, c.TEN_RUT_GON, c.DUONG_DAN_TRANG, c.DUONG_DAN_BIEU_TUONG, c.MO_TA, c.THU_TU_HIEN_THI, c.DANG_HOAT_DONG,
                                      (SELECT COUNT(*) FROM dbo.SANPHAM p WHERE p.ID_DANHMUC = c.ID_DANHMUC) AS ProductCount
                               FROM dbo.DANHMUC c WHERE c.ID_DANHMUC = @id";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@id", categoryId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read()) return MapCategory(r);
                    }
                }
            }
            return null;
        }

        public static CategoryInfo GetCategoryByPageUrl(string pageUrl)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT TOP 1 c.ID_DANHMUC, c.TEN_DANH_MUC, c.TEN_RUT_GON, c.DUONG_DAN_TRANG, c.DUONG_DAN_BIEU_TUONG, c.MO_TA, c.THU_TU_HIEN_THI, c.DANG_HOAT_DONG,
                                      (SELECT COUNT(*) FROM dbo.SANPHAM p WHERE p.ID_DANHMUC = c.ID_DANHMUC) AS ProductCount
                               FROM dbo.DANHMUC c WHERE c.DUONG_DAN_TRANG = @url OR c.TEN_RUT_GON = @url";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@url", pageUrl);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read()) return MapCategory(r);
                    }
                }
            }
            return null;
        }

        public static bool SaveCategory(CategoryInfo cat, out string errorMsg)
        {
            errorMsg = "";
            if (cat == null || string.IsNullOrWhiteSpace(cat.CategoryName))
            {
                errorMsg = "Tên danh mục không được để trống.";
                return false;
            }

            if (cat.CategoryName.Length > 100 || (cat.Slug ?? "").Length > 50 || (cat.PageUrl ?? "").Length > 100 ||
                (cat.IconPath ?? "").Length > 255 || (cat.Description ?? "").Length > 500)
            {
                errorMsg = "Tên danh mục tối đa 100 ký tự, slug 50, trang 100, biểu tượng 255 và mô tả 500.";
                return false;
            }
            if (string.IsNullOrWhiteSpace(cat.Slug))
            {
                cat.Slug = "cat-" + DateTime.Now.Ticks.ToString();
            }

            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                // Kiểm tra trùng tên danh mục (UC10)
                string checkSql = "SELECT COUNT(*) FROM dbo.DANHMUC WHERE (TEN_DANH_MUC = @name OR TEN_RUT_GON = @slug) AND ID_DANHMUC <> @id";
                using (SqlCommand chk = new SqlCommand(checkSql, conn))
                {
                    chk.Parameters.AddWithValue("@name", cat.CategoryName.Trim());
                    chk.Parameters.AddWithValue("@slug", cat.Slug.Trim());
                    chk.Parameters.AddWithValue("@id", cat.CategoryId);
                    if (Convert.ToInt32(chk.ExecuteScalar()) > 0)
                    {
                        errorMsg = "Tên danh mục hoặc Mã đường dẫn (Slug) đã tồn tại trong hệ thống!";
                        return false;
                    }
                }

                if (cat.CategoryId <= 0)
                {
                    string ins = @"INSERT INTO dbo.DANHMUC (TEN_DANH_MUC, TEN_RUT_GON, DUONG_DAN_TRANG, DUONG_DAN_BIEU_TUONG, MO_TA, THU_TU_HIEN_THI, DANG_HOAT_DONG)
                                   VALUES (@name, @slug, @url, @icon, @desc, @ord, @act)";
                    using (SqlCommand cmd = new SqlCommand(ins, conn))
                    {
                        cmd.Parameters.AddWithValue("@name", cat.CategoryName.Trim());
                        cmd.Parameters.AddWithValue("@slug", cat.Slug.Trim());
                        cmd.Parameters.AddWithValue("@url", string.IsNullOrWhiteSpace(cat.PageUrl) ? "SanPham.aspx" : cat.PageUrl.Trim());
                        cmd.Parameters.AddWithValue("@icon", string.IsNullOrWhiteSpace(cat.IconPath) ? "./BieuTuong/linhkien.png" : cat.IconPath.Trim());
                        cmd.Parameters.AddWithValue("@desc", (cat.Description ?? "").Trim());
                        cmd.Parameters.AddWithValue("@ord", cat.DisplayOrder > 0 ? cat.DisplayOrder : 10);
                        cmd.Parameters.AddWithValue("@act", cat.IsActive);
                        cmd.ExecuteNonQuery();
                    }
                }
                else
                {
                    string upd = @"UPDATE dbo.DANHMUC
                                   SET TEN_DANH_MUC = @name, TEN_RUT_GON = @slug, DUONG_DAN_TRANG = @url, DUONG_DAN_BIEU_TUONG = @icon,
                                       MO_TA = @desc, THU_TU_HIEN_THI = @ord, DANG_HOAT_DONG = @act
                                   WHERE ID_DANHMUC = @id";
                    using (SqlCommand cmd = new SqlCommand(upd, conn))
                    {
                        cmd.Parameters.AddWithValue("@name", cat.CategoryName.Trim());
                        cmd.Parameters.AddWithValue("@slug", cat.Slug.Trim());
                        cmd.Parameters.AddWithValue("@url", string.IsNullOrWhiteSpace(cat.PageUrl) ? "SanPham.aspx" : cat.PageUrl.Trim());
                        cmd.Parameters.AddWithValue("@icon", string.IsNullOrWhiteSpace(cat.IconPath) ? "./BieuTuong/linhkien.png" : cat.IconPath.Trim());
                        cmd.Parameters.AddWithValue("@desc", (cat.Description ?? "").Trim());
                        cmd.Parameters.AddWithValue("@ord", cat.DisplayOrder);
                        cmd.Parameters.AddWithValue("@act", cat.IsActive);
                        cmd.Parameters.AddWithValue("@id", cat.CategoryId);
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            return true;
        }

        public static bool DeleteCategory(int categoryId, out string errorMsg)
        {
            errorMsg = "";
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                // Ngoại lệ UC10: Nếu danh mục đang chứa sản phẩm trực thuộc, ngăn thao tác xóa
                using (SqlCommand chk = new SqlCommand("SELECT COUNT(*) FROM dbo.SANPHAM WHERE ID_DANHMUC = @id", conn))
                {
                    chk.Parameters.AddWithValue("@id", categoryId);
                    int prodCount = Convert.ToInt32(chk.ExecuteScalar());
                    if (prodCount > 0)
                    {
                        errorMsg = string.Format("Không thể xóa danh mục này vì đang chứa {0} sản phẩm trực thuộc! Vui lòng chuyển hoặc xóa các sản phẩm trước.", prodCount);
                        return false;
                    }
                }

                using (SqlCommand cmd = new SqlCommand("DELETE FROM dbo.DANHMUC WHERE ID_DANHMUC = @id", conn))
                {
                    cmd.Parameters.AddWithValue("@id", categoryId);
                    cmd.ExecuteNonQuery();
                }
            }
            return true;
        }

        // Quy đổi đường dẫn đã lưu trong cơ sở dữ liệu trước khi đổi tên tệp.
        private static readonly Dictionary<string, string> LegacyCategoryPages =
            new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            { "GamingLaptops.aspx", "MayTinhXachTayChoiGame.aspx" },
            { "Laptops.aspx", "MayTinhXachTay.aspx" },
            { "GamingPCs.aspx", "MayTinhChoiGame.aspx" },
            { "Workstations.aspx", "MayTram.aspx" },
            { "OfficePCs.aspx", "MayTinhVanPhong.aspx" },
            { "Components.aspx", "LinhKien.aspx" },
            { "MonitorsPrinters.aspx", "ManHinhMayIn.aspx" },
            { "KeyboardsMice.aspx", "BanPhimChuot.aspx" },
            { "Accessories.aspx", "PhuKien.aspx" },
            { "AudioVideo.aspx", "AmThanhHinhAnh.aspx" },
            { "Cooling.aspx", "TanNhiet.aspx" },
            { "NetworkingCameras.aspx", "ThietBiMangCamera.aspx" },
            { "Phones.aspx", "DienThoai.aspx" },
            { "Watches.aspx", "DongHoThongMinh.aspx" },
            { "Products.aspx", "SanPham.aspx" },
        };

        private static string LocalizeCategoryPage(string url)
        {
            if (string.IsNullOrEmpty(url)) return url;

            int suffixIndex = url.IndexOfAny(new[] { '?', '#' });
            string path = suffixIndex < 0 ? url : url.Substring(0, suffixIndex);
            int nameStart = path.StartsWith("./", StringComparison.Ordinal) ? 2
                : path.StartsWith("~/", StringComparison.Ordinal) ? 2
                : path.StartsWith("/", StringComparison.Ordinal) && !path.StartsWith("//", StringComparison.Ordinal) ? 1
                : 0;
            string newName;
            return LegacyCategoryPages.TryGetValue(path.Substring(nameStart), out newName)
                ? path.Substring(0, nameStart) + newName + (suffixIndex < 0 ? "" : url.Substring(suffixIndex))
                : url;
        }

        public static string LocalizeAssetPath(string url)
        {
            if (string.IsNullOrEmpty(url)) return url;

            int folderStart = url.StartsWith("./", StringComparison.Ordinal) ? 2
                : url.StartsWith("~/", StringComparison.Ordinal) ? 2
                : url.StartsWith("/", StringComparison.Ordinal) && !url.StartsWith("//", StringComparison.Ordinal) ? 1
                : 0;
            int folderEnd = url.IndexOf('/', folderStart);
            if (folderEnd < 0) return url;

            string folder = url.Substring(folderStart, folderEnd - folderStart);
            if (folder.Equals("Icon", StringComparison.OrdinalIgnoreCase))
                return url.Substring(0, folderStart) + "BieuTuong" + url.Substring(folderEnd);
            if (folder.Equals("Image", StringComparison.OrdinalIgnoreCase))
                return url.Substring(0, folderStart) + "HinhAnh" + url.Substring(folderEnd);
            return url;
        }

        private static CategoryInfo MapCategory(SqlDataReader r)
        {
            CategoryInfo c = new CategoryInfo();
            c.CategoryId = Convert.ToInt32(r["ID_DANHMUC"]);
            c.CategoryName = Convert.ToString(r["TEN_DANH_MUC"]);
            c.Slug = Convert.ToString(r["TEN_RUT_GON"]);
            c.PageUrl = r["DUONG_DAN_TRANG"] != DBNull.Value ? LocalizeCategoryPage(Convert.ToString(r["DUONG_DAN_TRANG"])) : "SanPham.aspx";
            c.IconPath = r["DUONG_DAN_BIEU_TUONG"] != DBNull.Value ? LocalizeAssetPath(Convert.ToString(r["DUONG_DAN_BIEU_TUONG"])) : "./BieuTuong/linhkien.png";
            c.Description = r["MO_TA"] != DBNull.Value ? Convert.ToString(r["MO_TA"]) : "";
            c.DisplayOrder = Convert.ToInt32(r["THU_TU_HIEN_THI"]);
            c.IsActive = Convert.ToBoolean(r["DANG_HOAT_DONG"]);
            c.ProductCount = r["ProductCount"] != DBNull.Value ? Convert.ToInt32(r["ProductCount"]) : 0;
            return c;
        }

        // ====================================================================
        // 3. SẢN PHẨM (UC03, UC04, UC05, UC09)
        // ====================================================================
        public static List<ProductInfo> GetDealProducts(int top)
        {
            List<ProductInfo> list = new List<ProductInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = string.Format(@"SELECT TOP {0} p.*, c.TEN_DANH_MUC
                               FROM dbo.SANPHAM p
                               INNER JOIN dbo.DANHMUC c ON p.ID_DANHMUC = c.ID_DANHMUC
                               WHERE p.TRANG_THAI = N'Đang kinh doanh' AND p.GIA_SOC = 1
                               ORDER BY p.ID_SANPHAM ASC", top);
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read()) list.Add(MapProduct(r));
                    }
                }
            }
            return list;
        }

        public static List<ProductInfo> GetTopSellingProducts(int top, int? categoryId)
        {
            List<ProductInfo> list = new List<ProductInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = string.Format(@"SELECT TOP {0} p.*, c.TEN_DANH_MUC
                               FROM dbo.SANPHAM p
                               INNER JOIN dbo.DANHMUC c ON p.ID_DANHMUC = c.ID_DANHMUC
                               WHERE p.TRANG_THAI = N'Đang kinh doanh'", top);
                if (categoryId.HasValue && categoryId.Value > 0)
                    sql += " AND p.ID_DANHMUC = @catId";
                sql += " ORDER BY p.SO_LUONG_DA_BAN DESC, p.ID_SANPHAM ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    if (categoryId.HasValue && categoryId.Value > 0)
                        cmd.Parameters.AddWithValue("@catId", categoryId.Value);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read()) list.Add(MapProduct(r));
                    }
                }
            }
            return list;
        }

        public static List<ProductInfo> SearchProducts(int? categoryId, string keyword, string brand, string priceRange, string sortBy, bool includeInactive)
        {
            List<ProductInfo> list = new List<ProductInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT p.*, c.TEN_DANH_MUC
                               FROM dbo.SANPHAM p
                               INNER JOIN dbo.DANHMUC c ON p.ID_DANHMUC = c.ID_DANHMUC
                               WHERE 1=1";

                if (!includeInactive)
                    sql += " AND p.TRANG_THAI = N'Đang kinh doanh'";

                if (categoryId.HasValue && categoryId.Value > 0)
                    sql += " AND p.ID_DANHMUC = @catId";

                string kwLower = (keyword ?? "").Trim().ToLower();
                bool isIntent = false;

                if (!string.IsNullOrWhiteSpace(kwLower))
                {
                    if (kwLower == "vga" || kwLower == "card man hinh" || kwLower == "card màn hình" || kwLower == "card do hoa" || kwLower == "card đồ họa" || kwLower == "gpu")
                    {
                        isIntent = true;
                        sql += " AND (p.TEN_SAN_PHAM LIKE N'%VGA%' OR p.MA_SAN_PHAM LIKE N'%VGA%' OR (p.ID_DANHMUC = 6 AND (p.TEN_SAN_PHAM LIKE N'%GeForce%' OR p.TEN_SAN_PHAM LIKE N'%RTX%' OR p.TEN_SAN_PHAM LIKE N'%GTX%' OR p.TEN_SAN_PHAM LIKE N'%Radeon%')))";
                    }
                    else if (kwLower == "pc" || kwLower == "máy tính bàn" || kwLower == "may tinh ban" || kwLower == "pc gaming" || kwLower == "pc do hoa" || kwLower == "pc đồ họa")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC IN (3, 4, 5) OR p.TEN_SAN_PHAM LIKE N'PC %' OR p.TEN_SAN_PHAM LIKE N'% PC %' OR p.TEN_SAN_PHAM LIKE N'Bộ Mini PC%')";
                    }
                    else if (kwLower == "laptop" || kwLower == "máy tính xách tay" || kwLower == "may tinh xach tay" || kwLower == "notebook")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC IN (1, 2) OR p.TEN_SAN_PHAM LIKE N'%Laptop%')";
                    }
                    else if (kwLower == "ram")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 6 AND (p.TEN_SAN_PHAM LIKE N'%RAM%' OR p.TEN_SAN_PHAM LIKE N'%Bộ nhớ trong%'))";
                    }
                    else if (kwLower == "cpu" || kwLower == "chip" || kwLower == "vi xử lý" || kwLower == "vi xu ly")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 6 AND (p.TEN_SAN_PHAM LIKE N'%CPU%' OR p.TEN_SAN_PHAM LIKE N'%Core i%' OR p.TEN_SAN_PHAM LIKE N'%Ryzen%'))";
                    }
                    else if (kwLower == "ssd" || kwLower == "ổ cứng" || kwLower == "o cung")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 6 AND (p.TEN_SAN_PHAM LIKE N'%SSD%' OR p.TEN_SAN_PHAM LIKE N'%Ổ Cứng%'))";
                    }
                    else if (kwLower == "main" || kwLower == "mainboard" || kwLower == "bo mạch chủ" || kwLower == "bo mach chu")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 6 AND (p.TEN_SAN_PHAM LIKE N'%Mainboard%' OR p.TEN_SAN_PHAM LIKE N'%Bo Mạch Chủ%'))";
                    }
                    else if (kwLower == "màn hình" || kwLower == "man hinh" || kwLower == "monitor")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 7 AND p.TEN_SAN_PHAM LIKE N'%Màn Hình%')";
                    }
                    else if (kwLower == "máy in" || kwLower == "may in" || kwLower == "printer")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 7 AND p.TEN_SAN_PHAM LIKE N'%Máy In%')";
                    }
                    else if (kwLower == "chuột" || kwLower == "chuot" || kwLower == "mouse")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 8 AND (p.TEN_SAN_PHAM LIKE N'%Chuột%' OR p.TEN_SAN_PHAM LIKE N'%Mouse%'))";
                    }
                    else if (kwLower == "bàn phím" || kwLower == "ban phim" || kwLower == "keyboard")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 8 AND (p.TEN_SAN_PHAM LIKE N'%Bàn Phím%' OR p.TEN_SAN_PHAM LIKE N'%Keyboard%'))";
                    }
                    else if (kwLower == "tai nghe" || kwLower == "headphone" || kwLower == "headset")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 10 AND (p.TEN_SAN_PHAM LIKE N'%Tai Nghe%' OR p.TEN_SAN_PHAM LIKE N'%Headset%'))";
                    }
                    else if (kwLower == "loa" || kwLower == "speaker")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 10 AND (p.TEN_SAN_PHAM LIKE N'%Loa %' OR p.TEN_SAN_PHAM LIKE N'%Speaker%'))";
                    }
                    else if (kwLower == "webcam" || kwLower == "camera" || kwLower == "cam")
                    {
                        isIntent = true;
                        sql += " AND ((p.ID_DANHMUC = 10 AND p.TEN_SAN_PHAM LIKE N'%Webcam%') OR (p.ID_DANHMUC = 12 AND p.TEN_SAN_PHAM LIKE N'%Camera%'))";
                    }
                    else if (kwLower == "tản nhiệt" || kwLower == "tan nhiet" || kwLower == "cooler" || kwLower == "aio")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 11)";
                    }
                    else if (kwLower == "đồng hồ" || kwLower == "dong ho" || kwLower == "watch" || kwLower == "smartwatch")
                    {
                        isIntent = true;
                        sql += " AND (p.ID_DANHMUC = 14)";
                    }
                    else
                    {
                        sql += " AND (p.TEN_SAN_PHAM LIKE @kw OR p.MA_SAN_PHAM LIKE @kw OR p.THUONG_HIEU LIKE @kw OR p.THONG_SO_KY_THUAT LIKE @kw OR c.TEN_DANH_MUC LIKE @kw)";
                    }
                }

                if (!string.IsNullOrWhiteSpace(brand))
                    sql += " AND p.THUONG_HIEU = @brand";

                if (!string.IsNullOrWhiteSpace(priceRange))
                {
                    if (priceRange == "under10")
                        sql += " AND p.GIA_BAN < 10000000";
                    else if (priceRange == "10to20")
                        sql += " AND p.GIA_BAN >= 10000000 AND p.GIA_BAN <= 20000000";
                    else if (priceRange == "20to30")
                        sql += " AND p.GIA_BAN > 20000000 AND p.GIA_BAN <= 30000000";
                    else if (priceRange == "over30")
                        sql += " AND p.GIA_BAN > 30000000";
                }

                if (sortBy == "price_asc")
                    sql += " ORDER BY p.GIA_BAN ASC";
                else if (sortBy == "price_desc")
                    sql += " ORDER BY p.GIA_BAN DESC";
                else if (sortBy == "newest")
                    sql += " ORDER BY p.NGAY_TAO DESC, p.ID_SANPHAM DESC";
                else
                {
                    if (!string.IsNullOrWhiteSpace(kwLower) && !isIntent)
                    {
                        sql += @" ORDER BY 
                            (CASE 
                                WHEN p.TEN_SAN_PHAM LIKE @kwStart THEN 100
                                WHEN p.TEN_SAN_PHAM LIKE @kw THEN 80
                                WHEN p.THUONG_HIEU LIKE @kw THEN 60
                                WHEN c.TEN_DANH_MUC LIKE @kw THEN 50
                                WHEN p.MA_SAN_PHAM LIKE @kw THEN 40
                                ELSE 20
                             END) DESC, p.SO_LUONG_DA_BAN DESC, p.ID_SANPHAM ASC";
                    }
                    else
                    {
                        sql += " ORDER BY p.SO_LUONG_DA_BAN DESC, p.ID_SANPHAM ASC";
                    }
                }

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    if (categoryId.HasValue && categoryId.Value > 0)
                        cmd.Parameters.AddWithValue("@catId", categoryId.Value);
                    if (!string.IsNullOrWhiteSpace(keyword) && !isIntent)
                    {
                        cmd.Parameters.AddWithValue("@kw", "%" + keyword.Trim() + "%");
                        cmd.Parameters.AddWithValue("@kwStart", keyword.Trim() + "%");
                    }
                    if (!string.IsNullOrWhiteSpace(brand))
                        cmd.Parameters.AddWithValue("@brand", brand.Trim());

                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read()) list.Add(MapProduct(r));
                    }
                }
            }
            return list;
        }

        public static List<string> GetAllBrands()
        {
            List<string> brands = new List<string>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlCommand cmd = new SqlCommand("SELECT DISTINCT THUONG_HIEU FROM dbo.SANPHAM WHERE TRANG_THAI = N'Đang kinh doanh' ORDER BY THUONG_HIEU ASC", conn))
                {
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            brands.Add(Convert.ToString(r["THUONG_HIEU"]));
                        }
                    }
                }
            }
            return brands;
        }

        public static ProductInfo GetProductById(int productId)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT p.*, c.TEN_DANH_MUC
                               FROM dbo.SANPHAM p
                               INNER JOIN dbo.DANHMUC c ON p.ID_DANHMUC = c.ID_DANHMUC
                               WHERE p.ID_SANPHAM = @id";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@id", productId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read()) return MapProduct(r);
                    }
                }
            }
            return null;
        }

        public static List<ProductInfo> GetRelatedProducts(int categoryId, int excludeProductId, int top)
        {
            List<ProductInfo> list = new List<ProductInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = string.Format(@"SELECT TOP {0} p.*, c.TEN_DANH_MUC
                               FROM dbo.SANPHAM p
                               INNER JOIN dbo.DANHMUC c ON p.ID_DANHMUC = c.ID_DANHMUC
                               WHERE p.ID_DANHMUC = @catId AND p.ID_SANPHAM <> @exId AND p.TRANG_THAI = N'Đang kinh doanh'
                               ORDER BY p.SO_LUONG_DA_BAN DESC", top);
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@catId", categoryId);
                    cmd.Parameters.AddWithValue("@exId", excludeProductId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read()) list.Add(MapProduct(r));
                    }
                }
            }
            return list;
        }

        public static bool AdminSaveProduct(ProductInfo p, int original, out string errorMsg, out int pending)
        {
            pending = 0;
            errorMsg = "";
            if (p == null || string.IsNullOrWhiteSpace(p.ProductCode) || string.IsNullOrWhiteSpace(p.ProductName))
            {
                errorMsg = "Mã sản phẩm và Tên sản phẩm không được để trống.";
                return false;
            }

            if (p.Status != "Đang kinh doanh" && p.Status != "Ngừng kinh doanh")
            {
                errorMsg = "Vui lòng chọn trạng thái kinh doanh hợp lệ.";
                return false;
            }

            if (p.ProductCode.Length > 30 || p.ProductName.Length > 250 || (p.Brand ?? "").Length > 50 ||
                (p.ImageUrl ?? "").Length > 255 || p.CategoryId <= 0 || GetCategoryById(p.CategoryId) == null)
            {
                errorMsg = "Hãy chọn danh mục hợp lệ. Mã tối đa 30 ký tự, tên 250, hãng 50 và đường dẫn ảnh 255.";
                return false;
            }

            if (p.Price < 0 || p.StockQuantity < 0)
            {
                errorMsg = "Giá bán và Số lượng tồn kho không được nhỏ hơn 0.";
                return false;
            }

            if (p.OldPrice < p.Price)
                p.OldPrice = p.Price;

            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                Ops.StockContext(conn,null,"Điều chỉnh",SecurityHelper.GetCurrentUser().Username,"Cập nhật thông tin sản phẩm");
                using (SqlCommand chk = new SqlCommand("SELECT COUNT(*) FROM dbo.SANPHAM WHERE MA_SAN_PHAM = @code AND ID_SANPHAM <> @id", conn))
                {
                    chk.Parameters.AddWithValue("@code", p.ProductCode.Trim());
                    chk.Parameters.AddWithValue("@id", p.ProductId);
                    if (Convert.ToInt32(chk.ExecuteScalar()) > 0)
                    {
                        errorMsg = "Mã sản phẩm '" + p.ProductCode + "' đã tồn tại trên hệ thống!";
                        return false;
                    }
                }

                if (p.ProductId <= 0)
                {
                    string ins = @"INSERT INTO dbo.SANPHAM (
                                       MA_SAN_PHAM, TEN_SAN_PHAM, ID_DANHMUC, THUONG_HIEU, GIA_CU, GIA_BAN, SO_LUONG_TON,
                                       SO_THANG_BAO_HANH, DUONG_DAN_ANH, THONG_SO_KY_THUAT, MO_TA, SO_UU_DAI, GIA_SOC, TRANG_THAI
                                   ) VALUES (
                                       @code, @name, @cat, @brand, @oldP, @price, @stock,
                                       @war, @img, @spec, @desc, @promo, @deal, @status
                                   )";
                    using (SqlCommand cmd = new SqlCommand(ins, conn))
                    {
                        cmd.Parameters.AddWithValue("@code", p.ProductCode.Trim());
                        cmd.Parameters.AddWithValue("@name", p.ProductName.Trim());
                        cmd.Parameters.AddWithValue("@cat", p.CategoryId);
                        cmd.Parameters.AddWithValue("@brand", string.IsNullOrWhiteSpace(p.Brand) ? "PCM" : p.Brand.Trim());
                        cmd.Parameters.AddWithValue("@oldP", p.OldPrice);
                        cmd.Parameters.AddWithValue("@price", p.Price);
                        cmd.Parameters.AddWithValue("@stock", p.StockQuantity);
                        cmd.Parameters.AddWithValue("@war", p.WarrantyMonths > 0 ? p.WarrantyMonths : 24);
                        cmd.Parameters.AddWithValue("@img", string.IsNullOrWhiteSpace(p.ImageUrl) ? "./anh pc/pc1.png" : p.ImageUrl.Trim());
                        cmd.Parameters.AddWithValue("@spec", (p.Specifications ?? "").Trim());
                        cmd.Parameters.AddWithValue("@desc", (p.Description ?? "").Trim());
                        cmd.Parameters.AddWithValue("@promo", p.PromoCount > 0 ? p.PromoCount : 2);
                        cmd.Parameters.AddWithValue("@deal", p.IsDeal);
                        cmd.Parameters.AddWithValue("@status", string.IsNullOrWhiteSpace(p.Status) ? "Đang kinh doanh" : p.Status);
                        cmd.ExecuteNonQuery();
                    }
                }
                else
                {
                    string upd = @"UPDATE dbo.SANPHAM
                                   SET MA_SAN_PHAM = @code, TEN_SAN_PHAM = @name, ID_DANHMUC = @cat, THUONG_HIEU = @brand,
                                       GIA_CU = @oldP, GIA_BAN = @price, SO_LUONG_TON = @stock, SO_THANG_BAO_HANH = @war,
                                       DUONG_DAN_ANH = @img, THONG_SO_KY_THUAT = @spec, MO_TA = @desc, GIA_SOC = @deal, TRANG_THAI = @status
                                   WHERE ID_SANPHAM = @id AND SO_LUONG_TON = @original";
                    using (var tx = conn.BeginTransaction())
                    using (SqlCommand cmd = new SqlCommand(upd, conn, tx))
                    {
                        if (p.Status == "Ngừng kinh doanh" &&
                            !CanRemoveProduct(conn, tx, p.ProductId, out errorMsg, out pending)) return false;

                        cmd.Parameters.AddWithValue("@code", p.ProductCode.Trim());
                        cmd.Parameters.AddWithValue("@name", p.ProductName.Trim());
                        cmd.Parameters.AddWithValue("@cat", p.CategoryId);
                        cmd.Parameters.AddWithValue("@brand", string.IsNullOrWhiteSpace(p.Brand) ? "PCM" : p.Brand.Trim());
                        cmd.Parameters.AddWithValue("@oldP", p.OldPrice);
                        cmd.Parameters.AddWithValue("@price", p.Price);
                        cmd.Parameters.AddWithValue("@stock", p.StockQuantity);
                        cmd.Parameters.AddWithValue("@war", p.WarrantyMonths > 0 ? p.WarrantyMonths : 24);
                        cmd.Parameters.AddWithValue("@img", string.IsNullOrWhiteSpace(p.ImageUrl) ? "./anh pc/pc1.png" : p.ImageUrl.Trim());
                        cmd.Parameters.AddWithValue("@spec", (p.Specifications ?? "").Trim());
                        cmd.Parameters.AddWithValue("@desc", (p.Description ?? "").Trim());
                        cmd.Parameters.AddWithValue("@deal", p.IsDeal);
                        cmd.Parameters.AddWithValue("@status", string.IsNullOrWhiteSpace(p.Status) ? "Đang kinh doanh" : p.Status);
                        cmd.Parameters.AddWithValue("@id", p.ProductId);
                        cmd.Parameters.AddWithValue("@original", original);
                        if (!TryStockUpdate(cmd, out errorMsg))
                        {
                            if (errorMsg.Length>0) return false;
                            errorMsg = "Sản phẩm đã bị xóa hoặc số lượng tồn đã thay đổi. Vui lòng kiểm tra lại trước khi lưu.";
                            return false;
                        }
                        tx.Commit();
                    }
                }
            }
            return true;
        }

        private static bool TryStockUpdate(SqlCommand cmd, out string error)
        {
            error="";
            try {return cmd.ExecuteNonQuery()==1;}
            catch(SqlException ex) { if(ex.Number!=51001) throw; error="Hãy xuất serial trong mục Kho hàng trước khi giảm tồn.";return false; }
        }

        public static bool StaffUpdateProduct(int productId, decimal price, int stockQuantity, int warrantyMonths, string specifications, string description, int original, out string errorMsg)
        {
            errorMsg = "";
            if (price < 0 || stockQuantity < 0)
            {
                errorMsg = "Giá bán và Số lượng tồn kho không hợp lệ.";
                return false;
            }

            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                Ops.StockContext(conn,null,"Điều chỉnh",SecurityHelper.GetCurrentUser().Username,"Cập nhật thông tin sản phẩm");
                string sql = @"UPDATE dbo.SANPHAM
                               SET GIA_BAN = @price, SO_LUONG_TON = @stock, SO_THANG_BAO_HANH = @war,
                                   THONG_SO_KY_THUAT = @spec, MO_TA = @desc
                               WHERE ID_SANPHAM = @id AND SO_LUONG_TON = @original";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@price", price);
                    cmd.Parameters.AddWithValue("@stock", stockQuantity);
                    cmd.Parameters.AddWithValue("@war", warrantyMonths > 0 ? warrantyMonths : 24);
                    cmd.Parameters.AddWithValue("@spec", (specifications ?? "").Trim());
                    cmd.Parameters.AddWithValue("@desc", (description ?? "").Trim());
                    cmd.Parameters.AddWithValue("@id", productId);
                    cmd.Parameters.AddWithValue("@original", original);
                    if (!TryStockUpdate(cmd, out errorMsg))
                    {
                        if (errorMsg.Length>0) return false;
                        errorMsg = "Sản phẩm đã bị xóa hoặc số lượng tồn đã thay đổi. Vui lòng kiểm tra lại trước khi lưu.";
                        return false;
                    }
                }
            }
            return true;
        }

        // Dùng cùng điều kiện cho thông báo chặn xóa và danh sách đơn cần xử lý.
        private const string OpenOrdersForProduct = @"o.TRANG_THAI_DON_HANG NOT IN (N'Đã giao', N'Đã hủy')
            AND EXISTS (SELECT 1 FROM dbo.CHITIETDONHANG d
                        WHERE d.ID_DONHANG = o.ID_DONHANG AND d.ID_SANPHAM = @productId)";

        private static bool CanRemoveProduct(SqlConnection conn, SqlTransaction tx, int productId,
                                             out string message, out int pending)
        {
            pending = 0;
            message = "";
            // Đặt hàng cũng lấy UPDLOCK trên sản phẩm trước khi ghi đơn.
            // Giữ khóa tới lúc commit để đơn mới không lọt giữa kiểm tra và xóa.
            using (var cmd = new SqlCommand(@"SELECT MA_SAN_PHAM FROM dbo.SANPHAM WITH (UPDLOCK, HOLDLOCK)
                                             WHERE ID_SANPHAM = @productId", conn, tx))
            {
                cmd.Parameters.AddWithValue("@productId", productId);
                object code = cmd.ExecuteScalar();
                if (code == null)
                {
                    message = "Sản phẩm không còn tồn tại. Vui lòng tải lại danh sách.";
                    return false;
                }

                cmd.CommandText = @"SELECT TOP (5) o.MA_DON_HANG, COUNT(*) OVER () AS SoDon
                    FROM dbo.DONHANG o WHERE " + OpenOrdersForProduct + " ORDER BY o.ID_DONHANG DESC";
                var codes = new List<string>();
                using (var reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        codes.Add(reader.GetString(0));
                        pending = reader.GetInt32(1);
                    }
                }
                if (pending == 0) return true;
                string more = pending > codes.Count ? " và " + (pending - codes.Count) + " đơn khác" : "";
                message = string.Format("Không thể xóa hoặc ngừng bán sản phẩm {0} vì còn {1} đơn chưa hoàn tất ({2}{3}). " +
                    "Hãy hủy các đơn đủ điều kiện hoặc chờ giao xong tất cả đơn rồi thử lại.",
                    code, pending, string.Join(", ", codes), more);
                return false;
            }
        }

        public static bool AdminDeleteProduct(int productId, out string message, out bool softDeleted, out int pending)
        {
            softDeleted = false;
            pending = 0;
            try
            {
                using (var conn = GetConnection())
                {
                    conn.Open();
                    using (var tx = conn.BeginTransaction())
                    {
                        if (!DeleteProductInTransaction(conn, tx, productId, out message, out softDeleted, out pending))
                            return false;
                        tx.Commit();
                        return true;
                    }
                }
            }
            catch (SqlException ex)
            {
                if (ex.Number != 547 && ex.Number != 1205 && ex.Number != -2) throw;
                softDeleted = false;
                message = "Chưa thể xóa sản phẩm. Vui lòng kiểm tra các đơn liên quan và tải lại danh sách.";
                return false;
            }
        }

        internal static bool DeleteProductInTransaction(SqlConnection conn, SqlTransaction tx, int productId,
                                                        out string message, out bool softDeleted, out int pending)
        {
            softDeleted = false;
            if (!CanRemoveProduct(conn, tx, productId, out message, out pending)) return false;
            using (var cmd = new SqlCommand(@"SELECT CASE WHEN
                    EXISTS (SELECT 1 FROM dbo.CHITIETDONHANG WHERE ID_SANPHAM = @id)
                    OR EXISTS (SELECT 1 FROM dbo.PC_SERIAL WHERE SanPham = @id)
                    OR EXISTS (SELECT 1 FROM dbo.PC_DANHGIA WHERE SanPham = @id)
                    THEN 1 ELSE 0 END", conn, tx))
            {
                cmd.Parameters.AddWithValue("@id", productId);
                softDeleted = (int)cmd.ExecuteScalar() == 1;
                cmd.CommandText = softDeleted
                    ? "UPDATE dbo.SANPHAM SET TRANG_THAI = N'Ngừng kinh doanh' WHERE ID_SANPHAM = @id"
                    : "DELETE FROM dbo.SANPHAM WHERE ID_SANPHAM = @id";
                cmd.ExecuteNonQuery();
                message = softDeleted
                    ? "Đã ngừng kinh doanh sản phẩm để giữ lịch sử đơn hàng, serial và đánh giá."
                    : "Đã xóa sản phẩm khỏi hệ thống.";
                return true;
            }
        }

        private static ProductInfo MapProduct(SqlDataReader r)
        {
            ProductInfo p = new ProductInfo();
            p.ProductId = Convert.ToInt32(r["ID_SANPHAM"]);
            p.ProductCode = Convert.ToString(r["MA_SAN_PHAM"]);
            p.ProductName = Convert.ToString(r["TEN_SAN_PHAM"]);
            p.CategoryId = Convert.ToInt32(r["ID_DANHMUC"]);
            p.CategoryName = r["TEN_DANH_MUC"] != DBNull.Value ? Convert.ToString(r["TEN_DANH_MUC"]) : "";
            p.Brand = Convert.ToString(r["THUONG_HIEU"]);
            p.OldPrice = Convert.ToDecimal(r["GIA_CU"]);
            p.Price = Convert.ToDecimal(r["GIA_BAN"]);
            p.StockQuantity = Convert.ToInt32(r["SO_LUONG_TON"]);
            p.WarrantyMonths = Convert.ToInt32(r["SO_THANG_BAO_HANH"]);
            p.ImageUrl = LocalizeAssetPath(Convert.ToString(r["DUONG_DAN_ANH"]));
            p.Specifications = r["THONG_SO_KY_THUAT"] != DBNull.Value ? Convert.ToString(r["THONG_SO_KY_THUAT"]) : "";
            p.Description = r["MO_TA"] != DBNull.Value ? Convert.ToString(r["MO_TA"]) : "";
            p.PromoCount = Convert.ToInt32(r["SO_UU_DAI"]);
            p.IsDeal = Convert.ToBoolean(r["GIA_SOC"]);
            p.SoldCount = Convert.ToInt32(r["SO_LUONG_DA_BAN"]);
            p.Status = Convert.ToString(r["TRANG_THAI"]);
            p.CreatedAt = Convert.ToDateTime(r["NGAY_TAO"]);
            return p;
        }

        // ====================================================================
        // 4. KHUYẾN MÃI VÀ MÃ GIẢM GIÁ (UC13, UC16)
        // ====================================================================
        public static List<PromotionInfo> GetAllPromotions(bool activeOnly)
        {
            List<PromotionInfo> list = new List<PromotionInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = "SELECT * FROM dbo.KHUYENMAI";
                if (activeOnly)
                    sql += " WHERE DANG_HOAT_DONG = 1 AND NGAY_BAT_DAU <= GETDATE() AND NGAY_KET_THUC >= CAST(GETDATE() AS date) AND SO_LUOT_DA_DUNG < GIOI_HAN_SU_DUNG";
                sql += " ORDER BY ID_KHUYENMAI DESC";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read()) list.Add(MapPromotion(r));
                    }
                }
            }
            return list;
        }

        public static VoucherCheckResult ValidateVoucher(string voucherCode, decimal orderSubTotal)
        {
            return ValidateVoucher(voucherCode, orderSubTotal, null);
        }

        public static VoucherCheckResult ValidateVoucher(string voucherCode, decimal orderSubTotal, List<CartItem> cartItems)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                return ValidateVoucher(voucherCode, orderSubTotal, cartItems, conn, null);
            }
        }

        internal static VoucherCheckResult ValidateVoucher(string voucherCode, decimal orderSubTotal, List<CartItem> cartItems, SqlConnection conn, SqlTransaction tran)
        {
            VoucherCheckResult res = new VoucherCheckResult();
            res.IsValid = false;
            res.DiscountAmount = 0;

            if (string.IsNullOrWhiteSpace(voucherCode))
            {
                res.Message = "Vui lòng nhập mã giảm giá.";
                return res;
            }

            string sql = "SELECT TOP 1 * FROM dbo.KHUYENMAI " + (tran == null ? "" : "WITH (UPDLOCK) ") + "WHERE MA_GIAM_GIA = @code";
            using (SqlCommand cmd = new SqlCommand(sql, conn, tran))
            {
                cmd.Parameters.AddWithValue("@code", voucherCode.Trim().ToUpper());
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        res.Message = "Mã khuyến mãi không tồn tại trên hệ thống.";
                        return res;
                    }

                    PromotionInfo promo = MapPromotion(r);
                    if (!promo.IsActive)
                    {
                        res.Message = "Mã khuyến mãi này đã ngừng áp dụng.";
                        return res;
                    }

                    DateTime now = DateTime.Now;
                    if (now < promo.StartDate)
                    {
                        res.Message = string.Format("Mã khuyến mãi chưa tới thời gian áp dụng (Bắt đầu từ {0:dd/MM/yyyy}).", promo.StartDate);
                        return res;
                    }

                    if (now.Date > promo.EndDate.Date)
                    {
                        res.Message = string.Format("Mã khuyến mãi '{0}' đã hết hạn sử dụng từ ngày {1:dd/MM/yyyy}.", promo.VoucherCode, promo.EndDate);
                        return res;
                    }

                    if (promo.UsedCount >= promo.UsageLimit)
                    {
                        res.Message = "Mã khuyến mãi đã hết lượt sử dụng.";
                        return res;
                    }

                    if (orderSubTotal < promo.MinOrderAmount)
                    {
                        res.Message = string.Format("Đơn hàng chưa đạt giá trị tối thiểu {0} để áp dụng mã này.", SecurityHelper.FormatCurrency(promo.MinOrderAmount));
                        return res;
                    }

                    if (promo.DiscountType == "COMBO" || !string.IsNullOrWhiteSpace(promo.RequiredProductIds))
                    {
                        List<int> reqIds = new List<int>();
                        if (!string.IsNullOrWhiteSpace(promo.RequiredProductIds))
                        {
                            string[] rawIds = promo.RequiredProductIds.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                            for (int i = 0; i < rawIds.Length; i++)
                            {
                                int pid = 0;
                                if (int.TryParse(rawIds[i].Trim(), out pid) && pid > 0 && !reqIds.Contains(pid))
                                    reqIds.Add(pid);
                            }
                        }

                        if (reqIds.Count > 0)
                        {
                            HashSet<int> cartIds = new HashSet<int>();
                            if (cartItems != null)
                            {
                                for (int i = 0; i < cartItems.Count; i++)
                                {
                                    if (cartItems[i] != null && cartItems[i].Quantity > 0)
                                        cartIds.Add(cartItems[i].ProductId);
                                }
                            }

                            List<string> missingNames = new List<string>();
                            for (int i = 0; i < reqIds.Count; i++)
                            {
                                if (!cartIds.Contains(reqIds[i]))
                                {
                                    ProductInfo mp = tran == null ? GetProductById(reqIds[i]) : null;
                                    missingNames.Add(mp != null ? ("[" + mp.ProductCode + "] " + mp.ProductName) : ("SP #" + reqIds[i]));
                                }
                            }

                            if (missingNames.Count > 0)
                            {
                                res.Message = "Mã combo '" + promo.VoucherCode + "' yêu cầu mua đủ các sản phẩm chỉ định. Còn thiếu: " + string.Join("; ", missingNames.ToArray());
                                return res;
                            }
                        }
                    }

                    decimal discount = 0;
                    if (promo.DiscountType == "PERCENT")
                    {
                        discount = Math.Round((orderSubTotal * promo.DiscountValue) / 100M);
                        if (promo.MaxDiscountAmount > 0 && discount > promo.MaxDiscountAmount)
                            discount = promo.MaxDiscountAmount;
                    }
                    else
                    {
                        discount = promo.DiscountValue;
                    }

                    if (discount > orderSubTotal)
                        discount = orderSubTotal;

                    res.IsValid = true;
                    res.DiscountAmount = discount;
                    res.Promotion = promo;
                    res.Message = string.Format("Áp dụng mã '{0}' thành công! Bạn được giảm {1}.", promo.VoucherCode, SecurityHelper.FormatCurrency(discount));
                    return res;
                }
            }
        }

        public static bool SavePromotion(PromotionInfo promo, out string errorMsg)
        {
            errorMsg = "";
            if (promo == null || string.IsNullOrWhiteSpace(promo.PromotionName) || string.IsNullOrWhiteSpace(promo.VoucherCode))
            {
                errorMsg = "Tên chương trình và Mã giảm giá không được để trống.";
                return false;
            }

            if (promo.PromotionName.Length > 150 || promo.VoucherCode.Length > 50 || (promo.Description ?? "").Length > 500 ||
                (promo.RequiredProductIds ?? "").Length > 500 || promo.UsageLimit <= 0 || promo.MinOrderAmount < 0 ||
                promo.MaxDiscountAmount < 0 || (promo.DiscountType != "AMOUNT" && promo.DiscountType != "PERCENT" && promo.DiscountType != "COMBO"))
            {
                errorMsg = "Kiểm tra độ dài thông tin, loại khuyến mãi, số lượt sử dụng và mức tiền tối thiểu/tối đa.";
                return false;
            }

            // Ngoại lệ UC13: Kiểm tra ngày kết thúc >= ngày bắt đầu và mức giảm hợp lệ
            if (promo.EndDate < promo.StartDate)
            {
                errorMsg = "Ngày kết thúc không được nhỏ hơn ngày bắt đầu!";
                return false;
            }

            if (promo.DiscountValue <= 0)
            {
                errorMsg = "Mức giảm giá phải lớn hơn 0!";
                return false;
            }

            if (promo.DiscountType == "PERCENT" && promo.DiscountValue > 100)
            {
                errorMsg = "Mức giảm theo phần trăm (%) không được vượt quá 100%!";
                return false;
            }

            if (promo.DiscountType == "COMBO")
            {
                string[] parts = (promo.RequiredProductIds ?? "").Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                if (new HashSet<string>(parts).Count < 2)
                {
                    errorMsg = "Khuyến mãi Combo phải chọn ít nhất 2 sản phẩm chỉ định (X, Y, Z)!";
                    return false;
                }
            }

            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlCommand chk = new SqlCommand("SELECT COUNT(*) FROM dbo.KHUYENMAI WHERE MA_GIAM_GIA = @code AND ID_KHUYENMAI <> @id", conn))
                {
                    chk.Parameters.AddWithValue("@code", promo.VoucherCode.Trim().ToUpper());
                    chk.Parameters.AddWithValue("@id", promo.PromotionId);
                    if (Convert.ToInt32(chk.ExecuteScalar()) > 0)
                    {
                        errorMsg = "Mã giảm giá '" + promo.VoucherCode.ToUpper() + "' đã tồn tại!";
                        return false;
                    }
                }

                if (promo.PromotionId > 0)
                {
                    using (SqlCommand check = new SqlCommand(@"SELECT COUNT(*) FROM dbo.KHUYENMAI k WHERE ID_KHUYENMAI=@id
                        AND (SO_LUOT_DA_DUNG > @lim OR (MA_GIAM_GIA <> @code AND EXISTS
                        (SELECT 1 FROM dbo.DONHANG d WHERE d.MA_GIAM_GIA=k.MA_GIAM_GIA)))", conn))
                    {
                        check.Parameters.AddWithValue("@id", promo.PromotionId);
                        check.Parameters.AddWithValue("@lim", promo.UsageLimit);
                        check.Parameters.AddWithValue("@code", promo.VoucherCode);
                        if (Convert.ToInt32(check.ExecuteScalar()) != 0)
                        {
                            errorMsg = "Không thể đổi mã đã có đơn hàng hoặc đặt giới hạn thấp hơn số lượt đã dùng.";
                            return false;
                        }
                    }
                }
                if (promo.PromotionId <= 0)
                {
                    string ins = @"INSERT INTO dbo.KHUYENMAI (
                                       TEN_KHUYEN_MAI, MA_GIAM_GIA, LOAI_GIAM_GIA, MUC_GIAM_GIA, GIA_TRI_DON_TOI_THIEU,
                                       MUC_GIAM_TOI_DA, GIOI_HAN_SU_DUNG, SO_LUOT_DA_DUNG, NGAY_BAT_DAU, NGAY_KET_THUC, MO_TA, DANG_HOAT_DONG, SAN_PHAM_AP_DUNG
                                   ) VALUES (
                                       @name, @code, @type, @val, @min, @max, @limit, 0, @start, @end, @desc, @act, @reqProds
                                   )";
                    using (SqlCommand cmd = new SqlCommand(ins, conn))
                    {
                        cmd.Parameters.AddWithValue("@name", promo.PromotionName.Trim());
                        cmd.Parameters.AddWithValue("@code", promo.VoucherCode.Trim().ToUpper());
                        cmd.Parameters.AddWithValue("@type", promo.DiscountType);
                        cmd.Parameters.AddWithValue("@val", promo.DiscountValue);
                        cmd.Parameters.AddWithValue("@min", promo.MinOrderAmount);
                        cmd.Parameters.AddWithValue("@max", promo.MaxDiscountAmount);
                        cmd.Parameters.AddWithValue("@limit", promo.UsageLimit > 0 ? promo.UsageLimit : 100);
                        cmd.Parameters.AddWithValue("@start", promo.StartDate);
                        cmd.Parameters.AddWithValue("@end", promo.EndDate);
                        cmd.Parameters.AddWithValue("@desc", (promo.Description ?? "").Trim());
                        cmd.Parameters.AddWithValue("@act", promo.IsActive);
                        cmd.Parameters.AddWithValue("@reqProds", string.IsNullOrWhiteSpace(promo.RequiredProductIds) ? (object)DBNull.Value : promo.RequiredProductIds.Trim());
                        cmd.ExecuteNonQuery();
                    }
                }
                else
                {
                    string upd = @"UPDATE dbo.KHUYENMAI
                                   SET TEN_KHUYEN_MAI = @name, MA_GIAM_GIA = @code, LOAI_GIAM_GIA = @type, MUC_GIAM_GIA = @val,
                                       GIA_TRI_DON_TOI_THIEU = @min, MUC_GIAM_TOI_DA = @max, GIOI_HAN_SU_DUNG = @limit,
                                       NGAY_BAT_DAU = @start, NGAY_KET_THUC = @end, MO_TA = @desc, DANG_HOAT_DONG = @act, SAN_PHAM_AP_DUNG = @reqProds
                                   WHERE ID_KHUYENMAI = @id";
                    using (SqlCommand cmd = new SqlCommand(upd, conn))
                    {
                        cmd.Parameters.AddWithValue("@name", promo.PromotionName.Trim());
                        cmd.Parameters.AddWithValue("@code", promo.VoucherCode.Trim().ToUpper());
                        cmd.Parameters.AddWithValue("@type", promo.DiscountType);
                        cmd.Parameters.AddWithValue("@val", promo.DiscountValue);
                        cmd.Parameters.AddWithValue("@min", promo.MinOrderAmount);
                        cmd.Parameters.AddWithValue("@max", promo.MaxDiscountAmount);
                        cmd.Parameters.AddWithValue("@limit", promo.UsageLimit > 0 ? promo.UsageLimit : 100);
                        cmd.Parameters.AddWithValue("@start", promo.StartDate);
                        cmd.Parameters.AddWithValue("@end", promo.EndDate);
                        cmd.Parameters.AddWithValue("@desc", (promo.Description ?? "").Trim());
                        cmd.Parameters.AddWithValue("@act", promo.IsActive);
                        cmd.Parameters.AddWithValue("@reqProds", string.IsNullOrWhiteSpace(promo.RequiredProductIds) ? (object)DBNull.Value : promo.RequiredProductIds.Trim());
                        cmd.Parameters.AddWithValue("@id", promo.PromotionId);
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            return true;
        }

        public static bool DeletePromotion(int promoId, out string errorMsg)
        {
            errorMsg = "";
            if (promoId <= 0)
            {
                errorMsg = "Mã khuyến mãi không hợp lệ.";
                return false;
            }
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlCommand del = new SqlCommand("DELETE k FROM dbo.KHUYENMAI k WHERE ID_KHUYENMAI = @id AND NOT EXISTS (SELECT 1 FROM dbo.DONHANG d WHERE d.MA_GIAM_GIA=k.MA_GIAM_GIA)", conn))
                {
                    del.Parameters.AddWithValue("@id", promoId);
                    if (del.ExecuteNonQuery() == 0)
                    {
                        errorMsg = "Mã không tồn tại hoặc đã có đơn hàng. Hãy chọn Ngừng áp dụng để giữ lịch sử.";
                        return false;
                    }
                }
            }
            return true;
        }

        private static PromotionInfo MapPromotion(SqlDataReader r)
        {
            PromotionInfo p = new PromotionInfo();
            p.PromotionId = Convert.ToInt32(r["ID_KHUYENMAI"]);
            p.PromotionName = Convert.ToString(r["TEN_KHUYEN_MAI"]);
            p.VoucherCode = Convert.ToString(r["MA_GIAM_GIA"]);
            p.DiscountType = Convert.ToString(r["LOAI_GIAM_GIA"]);
            p.DiscountValue = Convert.ToDecimal(r["MUC_GIAM_GIA"]);
            p.MinOrderAmount = Convert.ToDecimal(r["GIA_TRI_DON_TOI_THIEU"]);
            p.MaxDiscountAmount = Convert.ToDecimal(r["MUC_GIAM_TOI_DA"]);
            p.UsageLimit = Convert.ToInt32(r["GIOI_HAN_SU_DUNG"]);
            p.UsedCount = Convert.ToInt32(r["SO_LUOT_DA_DUNG"]);
            p.StartDate = Convert.ToDateTime(r["NGAY_BAT_DAU"]);
            p.EndDate = Convert.ToDateTime(r["NGAY_KET_THUC"]);
            p.Description = r["MO_TA"] != DBNull.Value ? Convert.ToString(r["MO_TA"]) : "";
            p.IsActive = Convert.ToBoolean(r["DANG_HOAT_DONG"]);
            p.RequiredProductIds = r["SAN_PHAM_AP_DUNG"] != DBNull.Value
                                   ? Convert.ToString(r["SAN_PHAM_AP_DUNG"]) : "";
            return p;
        }

        // ====================================================================
        // 5. ĐƠN HÀNG VÀ THỐNG KÊ DOANH THU (UC07, UC08, UC11, UC14)
        // ====================================================================
        public static List<OrderInfo> GetOrdersByUser(int userId)
        {
            List<OrderInfo> list = new List<OrderInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT o.*, u.TEN_DANG_NHAP AS CustomerUsername
                               FROM dbo.DONHANG o
                               INNER JOIN dbo.TAIKHOAN u ON o.ID_TAIKHOAN = u.ID_TAIKHOAN
                               WHERE o.ID_TAIKHOAN = @uid
                               ORDER BY o.ID_DONHANG DESC";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@uid", userId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            OrderInfo ord = MapOrder(r);
                            list.Add(ord);
                        }
                    }
                }

                for (int i = 0; i < list.Count; i++)
                {
                    list[i].Details = GetOrderDetails(conn, list[i].OrderId);
                }
            }
            return list;
        }

        public static List<OrderInfo> GetAllOrders(string statusFilter, string keyword, int openForProductId = 0)
        {
            List<OrderInfo> list = new List<OrderInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT o.*, u.TEN_DANG_NHAP AS CustomerUsername
                               FROM dbo.DONHANG o
                               INNER JOIN dbo.TAIKHOAN u ON o.ID_TAIKHOAN = u.ID_TAIKHOAN
                               WHERE 1=1";
                if (openForProductId > 0)
                    sql += " AND " + OpenOrdersForProduct;
                if (!string.IsNullOrWhiteSpace(statusFilter))
                    sql += " AND o.TRANG_THAI_DON_HANG = @st";
                if (!string.IsNullOrWhiteSpace(keyword))
                    sql += " AND (o.MA_DON_HANG LIKE @kw OR o.TEN_NGUOI_NHAN LIKE @kw OR o.DIEN_THOAI_NGUOI_NHAN LIKE @kw OR u.TEN_DANG_NHAP LIKE @kw)";
                sql += " ORDER BY o.ID_DONHANG DESC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    if (openForProductId > 0)
                        cmd.Parameters.AddWithValue("@productId", openForProductId);
                    if (!string.IsNullOrWhiteSpace(statusFilter))
                        cmd.Parameters.AddWithValue("@st", statusFilter.Trim());
                    if (!string.IsNullOrWhiteSpace(keyword))
                        cmd.Parameters.AddWithValue("@kw", "%" + keyword.Trim() + "%");

                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            list.Add(MapOrder(r));
                        }
                    }
                }

                for (int i = 0; i < list.Count; i++)
                {
                    list[i].Details = GetOrderDetails(conn, list[i].OrderId);
                }
            }
            return list;
        }

        public static OrderInfo GetOrderById(int orderId)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT o.*, u.TEN_DANG_NHAP AS CustomerUsername
                               FROM dbo.DONHANG o
                               INNER JOIN dbo.TAIKHOAN u ON o.ID_TAIKHOAN = u.ID_TAIKHOAN
                               WHERE o.ID_DONHANG = @id";
                OrderInfo ord = null;
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@id", orderId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read()) ord = MapOrder(r);
                    }
                }

                if (ord != null)
                {
                    ord.Details = GetOrderDetails(conn, ord.OrderId);
                    ord.History = GetOrderHistory(conn, ord.OrderId);
                }
                return ord;
            }
        }

        private static List<OrderDetailInfo> GetOrderDetails(SqlConnection conn, int orderId)
        {
            List<OrderDetailInfo> details = new List<OrderDetailInfo>();
            string sql = "SELECT * FROM dbo.CHITIETDONHANG WHERE ID_DONHANG = @oid ORDER BY ID_CHITIETDONHANG ASC";
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@oid", orderId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        OrderDetailInfo d = new OrderDetailInfo();
                        d.OrderDetailId = Convert.ToInt32(r["ID_CHITIETDONHANG"]);
                        d.OrderId = Convert.ToInt32(r["ID_DONHANG"]);
                        d.ProductId = Convert.ToInt32(r["ID_SANPHAM"]);
                        d.ProductCode = Convert.ToString(r["MA_SAN_PHAM"]);
                        d.ProductName = Convert.ToString(r["TEN_SAN_PHAM"]);
                        d.ImageUrl = r["DUONG_DAN_ANH"] != DBNull.Value ? LocalizeAssetPath(Convert.ToString(r["DUONG_DAN_ANH"])) : "./anh pc/pc1.png";
                        d.UnitPrice = Convert.ToDecimal(r["DON_GIA"]);
                        d.Quantity = Convert.ToInt32(r["SO_LUONG"]);
                        d.LineTotal = Convert.ToDecimal(r["THANH_TIEN"]);
                        details.Add(d);
                    }
                }
            }
            return details;
        }

        private static List<OrderHistoryInfo> GetOrderHistory(SqlConnection conn, int orderId)
        {
            List<OrderHistoryInfo> list = new List<OrderHistoryInfo>();
            string sql = "SELECT * FROM dbo.LICHSUTRANGTHAIDONHANG WHERE ID_DONHANG = @oid ORDER BY ID_LICHSU DESC";
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@oid", orderId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        OrderHistoryInfo h = new OrderHistoryInfo();
                        h.HistoryId = Convert.ToInt32(r["ID_LICHSU"]);
                        h.OrderId = Convert.ToInt32(r["ID_DONHANG"]);
                        h.Status = Convert.ToString(r["TRANG_THAI"]);
                        h.Note = r["GHI_CHU"] != DBNull.Value ? Convert.ToString(r["GHI_CHU"]) : "";
                        h.UpdatedBy = r["NGUOI_CAP_NHAT"] != DBNull.Value ? Convert.ToString(r["NGUOI_CAP_NHAT"]) : "";
                        h.UpdatedAt = Convert.ToDateTime(r["NGAY_CAP_NHAT"]);
                        list.Add(h);
                    }
                }
            }
            return list;
        }

        public static bool UpdateOrderStatus(int orderId, string newStatus, string updatedBy, string note, bool isCustomerAction, out string message, bool refundBeforeShipping = false)
        {
            message = "";
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                SqlTransaction tran = conn.BeginTransaction();
                try
                {
                    string currentStatus = "";
                    using (SqlCommand getCmd = new SqlCommand("SELECT TRANG_THAI_DON_HANG FROM dbo.DONHANG WITH (UPDLOCK) WHERE ID_DONHANG = @id", conn, tran))
                    {
                        getCmd.Parameters.AddWithValue("@id", orderId);
                        object val = getCmd.ExecuteScalar();
                        if (val == null)
                        {
                            tran.Rollback();
                            message = "Không tìm thấy đơn hàng.";
                            return false;
                        }
                        currentStatus = Convert.ToString(val);
                    }

                    if (refundBeforeShipping)
                    {
                        if (!SecurityHelper.IsAdmin() || newStatus!="Đã hủy" || isCustomerAction || String.IsNullOrWhiteSpace(note) ||
                            Ops.Run(conn,tran,@"UPDATE dbo.DONHANG SET TIEN_HOAN=TONG_TIEN OUTPUT inserted.ID_DONHANG WHERE ID_DONHANG=@p0
                            AND PHUONG_THUC_THANH_TOAN=N'QR' AND DA_THU_QR IS NOT NULL AND TIEN_HOAN=0
                            AND TRANG_THAI_DON_HANG IN (N'Chờ xác nhận',N'Đang chờ vận chuyển')", orderId).Rows.Count!=1)
                        {
                            tran.Rollback();message="Không thể hoàn tiền cho đơn tại trạng thái này.";return false;
                        }
                    }
                    string paymentError = Ops.Transition(conn,tran,orderId,newStatus,updatedBy);
                    if (paymentError.Length>0) { tran.Rollback(); message=paymentError; return false; }
                    string[] stages = { "Chờ xác nhận", "Đang chờ vận chuyển", "Đang vận chuyển", "Đang giao", "Đã giao" };
                    if ((note ?? "").Length > 300 || (newStatus != "Đã hủy" &&
                        (isCustomerAction || Array.IndexOf(stages, newStatus) <= Array.IndexOf(stages, currentStatus))))
                    {
                        tran.Rollback();
                        message = "Hãy chọn trạng thái tiếp theo và nhập ghi chú không quá 300 ký tự.";
                        return false;
                    }

                    if (currentStatus == "Đã hủy")
                    {
                        tran.Rollback();
                        message = "Đơn hàng này đã bị hủy trước đó, không thể cập nhật trạng thái.";
                        return false;
                    }

                    if (currentStatus == "Đã giao" && newStatus != "Đã giao")
                    {
                        tran.Rollback();
                        message = "Đơn hàng đã giao thành công, không thể thay đổi trạng thái.";
                        return false;
                    }

                    // Ngoại lệ UC08 & UC11: Chỉ cho phép hủy đơn khi ở trạng thái Chờ xác nhận hoặc Đang chờ vận chuyển
                    if (newStatus == "Đã hủy")
                    {
                        if (isCustomerAction && currentStatus != "Chờ xác nhận" && currentStatus != "Đang chờ vận chuyển")
                        {
                            tran.Rollback();
                            message = "Đơn hàng đã được bàn giao vận chuyển nên không thể hủy trực tiếp!";
                            return false;
                        }
                        if (!isCustomerAction && currentStatus != "Chờ xác nhận" && currentStatus != "Đang chờ vận chuyển")
                        {
                            tran.Rollback();
                            message = "Theo quy định (UC11), chỉ có thể hủy đơn khi đang ở trạng thái 'Chờ xác nhận' hoặc 'Đang chờ vận chuyển'!";
                            return false;
                        }

                        // Tự động hoàn trả số lượng tồn kho cho tất cả sản phẩm trong đơn
                        List<OrderDetailInfo> items = new List<OrderDetailInfo>();
                        using (SqlCommand dCmd = new SqlCommand("SELECT ID_SANPHAM, SO_LUONG FROM dbo.CHITIETDONHANG WHERE ID_DONHANG = @id ORDER BY ID_SANPHAM", conn, tran))
                        {
                            dCmd.Parameters.AddWithValue("@id", orderId);
                            using (SqlDataReader r = dCmd.ExecuteReader())
                            {
                                while (r.Read())
                                {
                                    OrderDetailInfo di = new OrderDetailInfo();
                                    di.ProductId = Convert.ToInt32(r["ID_SANPHAM"]);
                                    di.Quantity = Convert.ToInt32(r["SO_LUONG"]);
                                    items.Add(di);
                                }
                            }
                        }

                        for (int i = 0; i < items.Count; i++)
                        {
                            string restoreSql = @"UPDATE dbo.SANPHAM
                                                  SET SO_LUONG_TON = SO_LUONG_TON + @qty,
                                                      SO_LUONG_DA_BAN = CASE WHEN SO_LUONG_DA_BAN >= @qty THEN SO_LUONG_DA_BAN - @qty ELSE 0 END
                                                  WHERE ID_SANPHAM = @pid";
                            using (SqlCommand rCmd = new SqlCommand(restoreSql, conn, tran))
                            {
                                rCmd.Parameters.AddWithValue("@qty", items[i].Quantity);
                                rCmd.Parameters.AddWithValue("@pid", items[i].ProductId);
                                rCmd.ExecuteNonQuery();
                            }
                        }

                        // Một đơn chỉ có thể chuyển sang Đã hủy một lần dưới khóa cập nhật.
                        using (SqlCommand refund = new SqlCommand(@"UPDATE k SET SO_LUOT_DA_DUNG = SO_LUOT_DA_DUNG - 1
                            FROM dbo.KHUYENMAI k JOIN dbo.DONHANG d ON d.MA_GIAM_GIA = k.MA_GIAM_GIA
                            WHERE d.ID_DONHANG = @id AND k.SO_LUOT_DA_DUNG > 0", conn, tran))
                        {
                            refund.Parameters.AddWithValue("@id", orderId);
                            refund.ExecuteNonQuery();
                        }
                    }

                    using (SqlCommand updCmd = new SqlCommand("UPDATE dbo.DONHANG SET TRANG_THAI_DON_HANG = @st, NGAY_CAP_NHAT = GETDATE() WHERE ID_DONHANG = @id", conn, tran))
                    {
                        updCmd.Parameters.AddWithValue("@st", newStatus);
                        updCmd.Parameters.AddWithValue("@id", orderId);
                        updCmd.ExecuteNonQuery();
                    }

                    using (SqlCommand histCmd = new SqlCommand("INSERT INTO dbo.LICHSUTRANGTHAIDONHANG (ID_DONHANG, TRANG_THAI, GHI_CHU, NGUOI_CAP_NHAT) VALUES (@id, @st, @note, @by)", conn, tran))
                    {
                        histCmd.Parameters.AddWithValue("@id", orderId);
                        histCmd.Parameters.AddWithValue("@st", newStatus);
                        histCmd.Parameters.AddWithValue("@note", string.IsNullOrWhiteSpace(note) ? ("Cập nhật trạng thái sang " + newStatus) : note.Trim());
                        histCmd.Parameters.AddWithValue("@by", string.IsNullOrWhiteSpace(updatedBy) ? "system" : updatedBy);
                        histCmd.ExecuteNonQuery();
                    }

                    tran.Commit();
                    if (newStatus == "Đã hủy")
                        message = "Đã hủy đơn hàng và tự động hoàn trả số lượng tồn kho cho các sản phẩm trong đơn!";
                    else
                        message = "Cập nhật trạng thái đơn hàng sang '" + newStatus + "' thành công!";
                    return true;
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Trace.TraceError("Order status: {0}", ex);
                    if (tran.Connection != null) tran.Rollback();
                    message = "Không thể cập nhật đơn hàng. Vui lòng tải lại danh sách.";
                    return false;
                }
            }
        }

        public static RevenueStats GetRevenueStatistics(DateTime? fromDate, DateTime? toDate)
        {
            RevenueStats stats = new RevenueStats();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string dateFilter = "";
                if (fromDate.HasValue)
                    dateFilter += " AND NGAY_TAO >= @from";
                if (toDate.HasValue)
                    dateFilter += " AND NGAY_TAO < @to";

                // Doanh thu thực tế tính từ các đơn hàng có trạng thái 'Đã giao' (UC14)
                string sql = string.Format(@"
                    SELECT
                        ISNULL(SUM(CASE WHEN TRANG_THAI_DON_HANG = N'Đã giao' THEN TONG_TIEN-TIEN_HOAN ELSE 0 END), 0) AS TotalRevenue,
                        COUNT(*) AS TotalOrders,
                        ISNULL(SUM(CASE WHEN TRANG_THAI_DON_HANG = N'Đã giao' THEN 1 ELSE 0 END), 0) AS DeliveredOrders,
                        ISNULL(SUM(CASE WHEN TRANG_THAI_DON_HANG IN (N'Chờ xác nhận', N'Đang chờ vận chuyển') THEN 1 ELSE 0 END), 0) AS PendingOrders,
                        ISNULL(SUM(CASE WHEN TRANG_THAI_DON_HANG IN (N'Đang vận chuyển', N'Đang giao') THEN 1 ELSE 0 END), 0) AS ShippingOrders,
                        ISNULL(SUM(CASE WHEN TRANG_THAI_DON_HANG = N'Đã hủy' THEN 1 ELSE 0 END), 0) AS CancelledOrders
                    FROM dbo.DONHANG
                    WHERE 1=1 {0}", dateFilter);

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    AddPeriod(cmd, fromDate, toDate);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            stats.TotalRevenue = Convert.ToDecimal(r["TotalRevenue"]);
                            stats.TotalOrders = Convert.ToInt32(r["TotalOrders"]);
                            stats.DeliveredOrders = Convert.ToInt32(r["DeliveredOrders"]);
                            stats.PendingOrders = Convert.ToInt32(r["PendingOrders"]);
                            stats.ShippingOrders = Convert.ToInt32(r["ShippingOrders"]);
                            stats.CancelledOrders = Convert.ToInt32(r["CancelledOrders"]);
                        }
                    }
                }

                using (SqlCommand lowCmd = new SqlCommand("SELECT COUNT(*) FROM dbo.SANPHAM WHERE TRANG_THAI = N'Đang kinh doanh' AND SO_LUONG_TON <= 5", conn))
                {
                    stats.LowStockCount = Convert.ToInt32(lowCmd.ExecuteScalar());
                }
            }
            return stats;
        }

        public static List<ProductInfo> GetLowStockProducts(int threshold)
        {
            List<ProductInfo> list = new List<ProductInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT p.*, c.TEN_DANH_MUC
                               FROM dbo.SANPHAM p
                               INNER JOIN dbo.DANHMUC c ON p.ID_DANHMUC = c.ID_DANHMUC
                               WHERE p.TRANG_THAI = N'Đang kinh doanh' AND p.SO_LUONG_TON <= @th
                               ORDER BY p.SO_LUONG_TON ASC";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@th", threshold);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read()) list.Add(MapProduct(r));
                    }
                }
            }
            return list;
        }

        public static List<DailyRevenueItem> GetRevenueTimeline(DateTime? fromDate, DateTime? toDate)
        {
            List<DailyRevenueItem> list = new List<DailyRevenueItem>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"
                    SELECT 
                        CONVERT(VARCHAR(10), NGAY_TAO, 120) AS DayDate,
                        ISNULL(SUM(CASE WHEN TRANG_THAI_DON_HANG = N'Đã giao' THEN TONG_TIEN-TIEN_HOAN ELSE 0 END), 0) AS Revenue,
                        COUNT(*) AS OrderCount
                    FROM dbo.DONHANG
                    WHERE 1=1";
                if (fromDate.HasValue) sql += " AND NGAY_TAO >= @from";
                if (toDate.HasValue) sql += " AND NGAY_TAO < @to";
                sql += @" GROUP BY CONVERT(VARCHAR(10), NGAY_TAO, 120)
                          ORDER BY DayDate ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    AddPeriod(cmd, fromDate, toDate);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            DailyRevenueItem item = new DailyRevenueItem();
                            string dStr = Convert.ToString(r["DayDate"]);
                            DateTime dt;
                            if (DateTime.TryParse(dStr, out dt))
                                item.DateLabel = dt.ToString("dd/MM");
                            else
                                item.DateLabel = dStr;
                            item.Revenue = Convert.ToDecimal(r["Revenue"]);
                            item.OrderCount = Convert.ToInt32(r["OrderCount"]);
                            list.Add(item);
                        }
                    }
                }
            }
            return list;
        }

        private static void AddPeriod(SqlCommand cmd, DateTime? fromDate, DateTime? toDate)
        {
            cmd.Parameters.Add("@from", SqlDbType.DateTime2).Value = (object)fromDate ?? DBNull.Value;
            cmd.Parameters.Add("@to", SqlDbType.DateTime2).Value = (object)toDate ?? DBNull.Value;
        }

        public static List<CategoryRevenueItem> GetDeliveredSales(DateTime? fromDate, DateTime? toDate, out List<ProductSales> top)
        {
            var categories = new List<CategoryRevenueItem>();
            top = new List<ProductSales>();
            // Phân bổ theo tổng lũy kế để tổng sau làm tròn luôn bằng số tiền đã giao.
            const string sql = @"
                WITH lines AS (
                    SELECT d.ID_SANPHAM, IIF(rf.Id IS NULL,d.SO_LUONG,0) AS SO_LUONG, d.THANH_TIEN, o.TAM_TINH, o.TONG_TIEN, ISNULL(rf.SoTien,0) AS refunded,
                           CAST(SUM(d.THANH_TIEN) OVER (PARTITION BY o.ID_DONHANG ORDER BY d.ID_CHITIETDONHANG
                               ROWS UNBOUNDED PRECEDING) AS decimal(19,2)) AS running
                    FROM dbo.DONHANG o JOIN dbo.CHITIETDONHANG d ON d.ID_DONHANG=o.ID_DONHANG
                    LEFT JOIN dbo.PC_PHIEU rf ON rf.ChiTiet=d.ID_CHITIETDONHANG AND rf.Loai=N'Trả hàng' AND rf.TrangThai=N'Hoàn tất'
                    WHERE o.TRANG_THAI_DON_HANG=N'Đã giao'  AND (@from IS NULL OR o.NGAY_TAO>=@from)
                        AND (@to IS NULL OR o.NGAY_TAO<@to)
                )
                SELECT ID_SANPHAM, SUM(SO_LUONG) AS qty,
                    SUM(ISNULL(ROUND(running*TONG_TIEN/NULLIF(TAM_TINH,0),0) -
                        ROUND((running-THANH_TIEN)*TONG_TIEN/NULLIF(TAM_TINH,0),0),0)-refunded) AS net
                INTO #sales FROM lines GROUP BY ID_SANPHAM;
                SELECT c.TEN_DANH_MUC, SUM(s.qty), SUM(s.net)
                FROM #sales s JOIN dbo.SANPHAM p ON p.ID_SANPHAM=s.ID_SANPHAM
                JOIN dbo.DANHMUC c ON c.ID_DANHMUC=p.ID_DANHMUC
                GROUP BY c.ID_DANHMUC, c.TEN_DANH_MUC ORDER BY SUM(s.net) DESC;
                SELECT TOP 6 p.MA_SAN_PHAM, p.TEN_SAN_PHAM, s.qty, s.net
                FROM #sales s JOIN dbo.SANPHAM p ON p.ID_SANPHAM=s.ID_SANPHAM WHERE s.qty>0
                ORDER BY s.qty DESC, s.net DESC, s.ID_SANPHAM;";
            using (SqlConnection conn = GetConnection())
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                AddPeriod(cmd, fromDate, toDate);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read()) categories.Add(new CategoryRevenueItem {
                        CategoryName = r.GetString(0), TotalSold = r.GetInt32(1), TotalRevenue = r.GetDecimal(2)
                    });
                    r.NextResult();
                    while (r.Read()) top.Add(new ProductSales {
                        ProductCode = r.GetString(0), ProductName = r.GetString(1), SoldCount = r.GetInt32(2), Revenue = r.GetDecimal(3)
                    });
                }
            }
            return categories;
        }

        public static List<OrderStatusItem> GetOrderStatusDistribution(DateTime? fromDate, DateTime? toDate)
        {
            List<OrderStatusItem> list = new List<OrderStatusItem>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"
                    SELECT 
                        TRANG_THAI_DON_HANG,
                        COUNT(*) AS Cnt,
                        ISNULL(SUM(TONG_TIEN), 0) AS TotalAmt
                    FROM dbo.DONHANG
                    WHERE (@from IS NULL OR NGAY_TAO>=@from) AND (@to IS NULL OR NGAY_TAO<@to)
                    GROUP BY TRANG_THAI_DON_HANG
                    ORDER BY Cnt DESC";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    AddPeriod(cmd, fromDate, toDate);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            OrderStatusItem item = new OrderStatusItem();
                            item.StatusName = Convert.ToString(r["TRANG_THAI_DON_HANG"]);
                            item.Count = Convert.ToInt32(r["Cnt"]);
                            item.TotalAmount = Convert.ToDecimal(r["TotalAmt"]);
                            if (item.StatusName == "Đã giao") item.ColorHex = "#10b981";
                            else if (item.StatusName == "Đang giao" || item.StatusName == "Đang vận chuyển") item.ColorHex = "#3b82f6";
                            else if (item.StatusName == "Đang chờ vận chuyển") item.ColorHex = "#06b6d4";
                            else if (item.StatusName == "Chờ xác nhận") item.ColorHex = "#f59e0b";
                            else if (item.StatusName == "Đã hủy") item.ColorHex = "#ef4444";
                            else item.ColorHex = "#6b7280";
                            list.Add(item);
                        }
                    }
                }
            }
            return list;
        }

        public static void SaveContact(string fullName, string phone, string email, string title, string content)
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"INSERT INTO dbo.LIENHE (HO_TEN, SO_DIEN_THOAI, THU_DIEN_TU, TIEU_DE, NOI_DUNG)
                               VALUES (@fn, @ph, @em, @ti, @co)";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@fn", (fullName ?? "").Trim());
                    cmd.Parameters.AddWithValue("@ph", (phone ?? "").Trim());
                    cmd.Parameters.AddWithValue("@em", (email ?? "").Trim());
                    cmd.Parameters.AddWithValue("@ti", (title ?? "").Trim());
                    cmd.Parameters.AddWithValue("@co", (content ?? "").Trim());
                    cmd.ExecuteNonQuery();
                }
            }
        }

        private static OrderInfo MapOrder(SqlDataReader r)
        {
            OrderInfo o = new OrderInfo();
            o.OrderId = Convert.ToInt32(r["ID_DONHANG"]);
            o.OrderCode = Convert.ToString(r["MA_DON_HANG"]);
            o.UserId = Convert.ToInt32(r["ID_TAIKHOAN"]);
            o.CustomerUsername = r["CustomerUsername"] != DBNull.Value ? Convert.ToString(r["CustomerUsername"]) : "";
            o.ReceiverName = Convert.ToString(r["TEN_NGUOI_NHAN"]);
            o.ReceiverPhone = Convert.ToString(r["DIEN_THOAI_NGUOI_NHAN"]);
            o.ShippingAddress = Convert.ToString(r["DIA_CHI_GIAO_HANG"]);
            o.Note = r["GHI_CHU"] != DBNull.Value ? Convert.ToString(r["GHI_CHU"]) : "";
            o.PaymentMethod = Convert.ToString(r["PHUONG_THUC_THANH_TOAN"]);
            o.SubTotal = Convert.ToDecimal(r["TAM_TINH"]);
            o.VoucherCode = r["MA_GIAM_GIA"] != DBNull.Value ? Convert.ToString(r["MA_GIAM_GIA"]) : "";
            o.DiscountAmount = Convert.ToDecimal(r["SO_TIEN_GIAM"]);
            o.QrPaid = r["DA_THU_QR"] != DBNull.Value;
            o.Refunded = Convert.ToDecimal(r["TIEN_HOAN"]);
            o.TotalAmount = Convert.ToDecimal(r["TONG_TIEN"]);
            o.OrderStatus = Convert.ToString(r["TRANG_THAI_DON_HANG"]);
            o.CreatedAt = Convert.ToDateTime(r["NGAY_TAO"]);
            o.UpdatedAt = Convert.ToDateTime(r["NGAY_CAP_NHAT"]);
            return o;
        }

        // ====================================================================
        // 7. SỔ ĐỊA CHỈ GIAO HÀNG (NHIỀU ĐỊA CHỈ + MẶC ĐỊNH + API TỈNH THÀNH VN)
        // ====================================================================
        public static List<ShippingAddressInfo> GetUserAddresses(int userId)
        {
            List<ShippingAddressInfo> list = new List<ShippingAddressInfo>();
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                string sql = @"SELECT * FROM dbo.DIACHIGIAOHANG WHERE ID_TAIKHOAN = @uid ORDER BY LA_MAC_DINH DESC, ID_DIACHI DESC";
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@uid", userId);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            ShippingAddressInfo a = new ShippingAddressInfo();
                            a.AddressId = Convert.ToInt32(r["ID_DIACHI"]);
                            a.UserId = Convert.ToInt32(r["ID_TAIKHOAN"]);
                            a.ReceiverName = Convert.ToString(r["TEN_NGUOI_NHAN"]);
                            a.Phone = Convert.ToString(r["SO_DIEN_THOAI"]);
                            a.Province = Convert.ToString(r["TINH_THANH"]);
                            a.Ward = Convert.ToString(r["PHUONG_XA"]);
                            a.StreetDetail = Convert.ToString(r["DIA_CHI_CHI_TIET"]);
                            a.IsDefault = Convert.ToBoolean(r["LA_MAC_DINH"]);
                            list.Add(a);
                        }
                    }
                }
            }
            return list;
        }

        public static ShippingAddressInfo GetAddressById(int addressId, int userId)
        {
            List<ShippingAddressInfo> all = GetUserAddresses(userId);
            for (int i = 0; i < all.Count; i++)
            {
                if (all[i].AddressId == addressId) return all[i];
            }
            return null;
        }

        public static bool SaveUserAddress(ShippingAddressInfo addr, out string errorMsg)
        {
            errorMsg = "";
            if (addr == null || addr.UserId <= 0)
            {
                errorMsg = "Tài khoản không hợp lệ.";
                return false;
            }
            if (string.IsNullOrWhiteSpace(addr.ReceiverName) || string.IsNullOrWhiteSpace(addr.Phone)
                || string.IsNullOrWhiteSpace(addr.Province) || string.IsNullOrWhiteSpace(addr.Ward)
                || string.IsNullOrWhiteSpace(addr.StreetDetail))
            {
                errorMsg = "Vui lòng nhập đầy đủ họ tên, số điện thoại, tỉnh/thành, phường/xã và số nhà/tên đường.";
                return false;
            }

            if (addr.FullAddress.Length > 255 || addr.ReceiverName.Length > 100 || addr.Ward.Length > 100 ||
                addr.Province.Length > 100 || !SecurityHelper.IsPhoneValid(addr.Phone))
            {
                errorMsg = "Kiểm tra số điện thoại, họ tên, tỉnh/thành, phường/xã (tối đa 100 ký tự mỗi mục) và địa chỉ đầy đủ (255 ký tự).";
                return false;
            }
            bool saved = ChangeAddress(addr.UserId, addr.AddressId, addr, false);
            if (!saved) errorMsg = "Địa chỉ không còn tồn tại. Vui lòng tải lại sổ địa chỉ.";
            return saved;
        }

        public static bool SetDefaultAddress(int addressId, int userId)
        {
            return ChangeAddress(userId, addressId, null, false);
        }

        public static bool DeleteUserAddress(int addressId, int userId)
        {
            return ChangeAddress(userId, addressId, null, true);
        }

        private static bool ChangeAddress(int userId, int addressId, ShippingAddressInfo address, bool delete)
        {
            // Khóa theo tài khoản. Ghi sổ địa chỉ và đồng bộ hồ sơ trong cùng giao dịch.
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                using (SqlTransaction tran = conn.BeginTransaction())
                using (SqlCommand cmd = conn.CreateCommand())
                {
                    cmd.Transaction = tran;
                    cmd.Parameters.AddWithValue("@uid", userId);
                    cmd.Parameters.AddWithValue("@id", addressId);
                    cmd.CommandText = "SELECT ID_TAIKHOAN FROM dbo.TAIKHOAN WITH (UPDLOCK) WHERE ID_TAIKHOAN=@uid";
                    if (cmd.ExecuteScalar() == null) return false;

                    if (address != null)
                    {
                        cmd.Parameters.AddWithValue("@name", address.ReceiverName.Trim());
                        cmd.Parameters.AddWithValue("@phone", address.Phone.Trim());
                        cmd.Parameters.AddWithValue("@prov", address.Province.Trim());
                        cmd.Parameters.AddWithValue("@ward", address.Ward.Trim());
                        cmd.Parameters.AddWithValue("@street", address.StreetDetail.Trim());
                        if (addressId <= 0)
                        {
                            cmd.CommandText = @"INSERT INTO dbo.DIACHIGIAOHANG
                                (ID_TAIKHOAN,TEN_NGUOI_NHAN,SO_DIEN_THOAI,TINH_THANH,PHUONG_XA,DIA_CHI_CHI_TIET)
                                VALUES (@uid,@name,@phone,@prov,@ward,@street); SELECT SCOPE_IDENTITY();";
                            cmd.Parameters["@id"].Value = Convert.ToInt32(cmd.ExecuteScalar());
                        }
                        else
                        {
                            cmd.CommandText = @"UPDATE dbo.DIACHIGIAOHANG SET TEN_NGUOI_NHAN=@name, SO_DIEN_THOAI=@phone,
                                TINH_THANH=@prov, PHUONG_XA=@ward, DIA_CHI_CHI_TIET=@street
                                WHERE ID_TAIKHOAN=@uid AND ID_DIACHI=@id";
                            if (cmd.ExecuteNonQuery() != 1) return false;
                        }
                    }

                    if (delete)
                    {
                        cmd.CommandText = "DELETE FROM dbo.DIACHIGIAOHANG WHERE ID_TAIKHOAN=@uid AND ID_DIACHI=@id";
                        if (cmd.ExecuteNonQuery() != 1) return false;
                    }
                    else if (address == null || address.IsDefault)
                    {
                        cmd.CommandText = "UPDATE dbo.DIACHIGIAOHANG SET LA_MAC_DINH=0 WHERE ID_TAIKHOAN=@uid AND LA_MAC_DINH=1";
                        cmd.ExecuteNonQuery();
                        cmd.CommandText = "UPDATE dbo.DIACHIGIAOHANG SET LA_MAC_DINH=1 WHERE ID_TAIKHOAN=@uid AND ID_DIACHI=@id";
                        if (cmd.ExecuteNonQuery() != 1) return false;
                    }

                    cmd.CommandText = @"
                        IF NOT EXISTS (SELECT 1 FROM dbo.DIACHIGIAOHANG WHERE ID_TAIKHOAN=@uid AND LA_MAC_DINH=1)
                            UPDATE dbo.DIACHIGIAOHANG SET LA_MAC_DINH=1
                            WHERE ID_DIACHI=(SELECT MAX(ID_DIACHI) FROM dbo.DIACHIGIAOHANG WHERE ID_TAIKHOAN=@uid);
                        UPDATE dbo.TAIKHOAN SET DIA_CHI=COALESCE((SELECT CONCAT(DIA_CHI_CHI_TIET, N', ', PHUONG_XA, N', ', TINH_THANH)
                            FROM dbo.DIACHIGIAOHANG WHERE ID_TAIKHOAN=@uid AND LA_MAC_DINH=1), N'')
                        WHERE ID_TAIKHOAN=@uid";
                    cmd.ExecuteNonQuery();
                    tran.Commit();
                    return true;
                }
            }
        }
    }
}
