-- ============================================================================
-- CƠ SỞ DỮ LIỆU: PCMComputerDB (Hệ thống Website Bán Máy Tính và Linh Kiện)
-- Hệ quản trị CSDL: Microsoft SQL Server (.\SQLEXPRESS)
-- Bám sát tài liệu đặc tả: Website-Laptop-Linh-Kien.docx (FR01 - FR16, UC01 - UC16)
-- ============================================================================

USE master;
GO

IF DB_ID(N'PCMComputerDB') IS NULL
    EXEC(N'CREATE DATABASE [PCMComputerDB]');
GO

USE [PCMComputerDB];
GO

-- Các chỉ mục có điều kiện cần cùng thiết lập trên SSMS và sqlcmd.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

SET XACT_ABORT ON;
GO

-- Nâng cấp cơ sở dữ liệu đang có bằng cách đổi tên tại chỗ.
IF EXISTS (SELECT 1 FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo'))
BEGIN
    DECLARE @Bang TABLE (TenCu SYSNAME NOT NULL, TenMoi SYSNAME NOT NULL);
    INSERT INTO @Bang (TenCu, TenMoi)
    VALUES
        (N'Users', N'TAIKHOAN'),
        (N'Categories', N'DANHMUC'),
        (N'Products', N'SANPHAM'),
        (N'Promotions', N'KHUYENMAI'),
        (N'Orders', N'DONHANG'),
        (N'OrderDetails', N'CHITIETDONHANG'),
        (N'OrderStatusHistory', N'LICHSUTRANGTHAIDONHANG'),
        (N'Contacts', N'LIENHE');

    DECLARE @Cot TABLE (TenBang SYSNAME, TenCu SYSNAME, TenMoi SYSNAME);
    INSERT INTO @Cot (TenBang, TenCu, TenMoi)
    VALUES
        (N'TAIKHOAN', N'UserId', N'ID_TAIKHOAN'),
        (N'TAIKHOAN', N'Username', N'TEN_DANG_NHAP'),
        (N'TAIKHOAN', N'PasswordHash', N'MA_BAM_MAT_KHAU'),
        (N'TAIKHOAN', N'FullName', N'HO_TEN'),
        (N'TAIKHOAN', N'Email', N'THU_DIEN_TU'),
        (N'TAIKHOAN', N'Phone', N'SO_DIEN_THOAI'),
        (N'TAIKHOAN', N'Address', N'DIA_CHI'),
        (N'TAIKHOAN', N'Role', N'VAI_TRO'),
        (N'TAIKHOAN', N'IsLocked', N'BI_KHOA'),
        (N'TAIKHOAN', N'CreatedAt', N'NGAY_TAO'),
        (N'DANHMUC', N'CategoryId', N'ID_DANHMUC'),
        (N'DANHMUC', N'CategoryName', N'TEN_DANH_MUC'),
        (N'DANHMUC', N'Slug', N'TEN_RUT_GON'),
        (N'DANHMUC', N'PageUrl', N'DUONG_DAN_TRANG'),
        (N'DANHMUC', N'IconPath', N'DUONG_DAN_BIEU_TUONG'),
        (N'DANHMUC', N'Description', N'MO_TA'),
        (N'DANHMUC', N'DisplayOrder', N'THU_TU_HIEN_THI'),
        (N'DANHMUC', N'IsActive', N'DANG_HOAT_DONG'),
        (N'SANPHAM', N'ProductId', N'ID_SANPHAM'),
        (N'SANPHAM', N'ProductCode', N'MA_SAN_PHAM'),
        (N'SANPHAM', N'ProductName', N'TEN_SAN_PHAM'),
        (N'SANPHAM', N'CategoryId', N'ID_DANHMUC'),
        (N'SANPHAM', N'Brand', N'THUONG_HIEU'),
        (N'SANPHAM', N'OldPrice', N'GIA_CU'),
        (N'SANPHAM', N'Price', N'GIA_BAN'),
        (N'SANPHAM', N'StockQuantity', N'SO_LUONG_TON'),
        (N'SANPHAM', N'WarrantyMonths', N'SO_THANG_BAO_HANH'),
        (N'SANPHAM', N'ImageUrl', N'DUONG_DAN_ANH'),
        (N'SANPHAM', N'Specifications', N'THONG_SO_KY_THUAT'),
        (N'SANPHAM', N'Description', N'MO_TA'),
        (N'SANPHAM', N'PromoCount', N'SO_UU_DAI'),
        (N'SANPHAM', N'IsDeal', N'GIA_SOC'),
        (N'SANPHAM', N'SoldCount', N'SO_LUONG_DA_BAN'),
        (N'SANPHAM', N'Status', N'TRANG_THAI'),
        (N'SANPHAM', N'CreatedAt', N'NGAY_TAO'),
        (N'KHUYENMAI', N'PromotionId', N'ID_KHUYENMAI'),
        (N'KHUYENMAI', N'PromotionName', N'TEN_KHUYEN_MAI'),
        (N'KHUYENMAI', N'VoucherCode', N'MA_GIAM_GIA'),
        (N'KHUYENMAI', N'DiscountType', N'LOAI_GIAM_GIA'),
        (N'KHUYENMAI', N'DiscountValue', N'MUC_GIAM_GIA'),
        (N'KHUYENMAI', N'MinOrderAmount', N'GIA_TRI_DON_TOI_THIEU'),
        (N'KHUYENMAI', N'MaxDiscountAmount', N'MUC_GIAM_TOI_DA'),
        (N'KHUYENMAI', N'UsageLimit', N'GIOI_HAN_SU_DUNG'),
        (N'KHUYENMAI', N'UsedCount', N'SO_LUOT_DA_DUNG'),
        (N'KHUYENMAI', N'StartDate', N'NGAY_BAT_DAU'),
        (N'KHUYENMAI', N'EndDate', N'NGAY_KET_THUC'),
        (N'KHUYENMAI', N'Description', N'MO_TA'),
        (N'KHUYENMAI', N'IsActive', N'DANG_HOAT_DONG'),
        (N'DONHANG', N'OrderId', N'ID_DONHANG'),
        (N'DONHANG', N'OrderCode', N'MA_DON_HANG'),
        (N'DONHANG', N'UserId', N'ID_TAIKHOAN'),
        (N'DONHANG', N'ReceiverName', N'TEN_NGUOI_NHAN'),
        (N'DONHANG', N'ReceiverPhone', N'DIEN_THOAI_NGUOI_NHAN'),
        (N'DONHANG', N'ShippingAddress', N'DIA_CHI_GIAO_HANG'),
        (N'DONHANG', N'Note', N'GHI_CHU'),
        (N'DONHANG', N'PaymentMethod', N'PHUONG_THUC_THANH_TOAN'),
        (N'DONHANG', N'SubTotal', N'TAM_TINH'),
        (N'DONHANG', N'VoucherCode', N'MA_GIAM_GIA'),
        (N'DONHANG', N'DiscountAmount', N'SO_TIEN_GIAM'),
        (N'DONHANG', N'TotalAmount', N'TONG_TIEN'),
        (N'DONHANG', N'OrderStatus', N'TRANG_THAI_DON_HANG'),
        (N'DONHANG', N'CreatedAt', N'NGAY_TAO'),
        (N'DONHANG', N'UpdatedAt', N'NGAY_CAP_NHAT'),
        (N'CHITIETDONHANG', N'OrderDetailId', N'ID_CHITIETDONHANG'),
        (N'CHITIETDONHANG', N'OrderId', N'ID_DONHANG'),
        (N'CHITIETDONHANG', N'ProductId', N'ID_SANPHAM'),
        (N'CHITIETDONHANG', N'ProductCode', N'MA_SAN_PHAM'),
        (N'CHITIETDONHANG', N'ProductName', N'TEN_SAN_PHAM'),
        (N'CHITIETDONHANG', N'ImageUrl', N'DUONG_DAN_ANH'),
        (N'CHITIETDONHANG', N'UnitPrice', N'DON_GIA'),
        (N'CHITIETDONHANG', N'Quantity', N'SO_LUONG'),
        (N'CHITIETDONHANG', N'LineTotal', N'THANH_TIEN'),
        (N'LICHSUTRANGTHAIDONHANG', N'HistoryId', N'ID_LICHSU'),
        (N'LICHSUTRANGTHAIDONHANG', N'OrderId', N'ID_DONHANG'),
        (N'LICHSUTRANGTHAIDONHANG', N'Status', N'TRANG_THAI'),
        (N'LICHSUTRANGTHAIDONHANG', N'Note', N'GHI_CHU'),
        (N'LICHSUTRANGTHAIDONHANG', N'UpdatedBy', N'NGUOI_CAP_NHAT'),
        (N'LICHSUTRANGTHAIDONHANG', N'UpdatedAt', N'NGAY_CAP_NHAT'),
        (N'LIENHE', N'ContactId', N'ID_LIENHE'),
        (N'LIENHE', N'FullName', N'HO_TEN'),
        (N'LIENHE', N'Phone', N'SO_DIEN_THOAI'),
        (N'LIENHE', N'Email', N'THU_DIEN_TU'),
        (N'LIENHE', N'Title', N'TIEU_DE'),
        (N'LIENHE', N'Content', N'NOI_DUNG'),
        (N'LIENHE', N'CreatedAt', N'NGAY_TAO'),
        (N'LIENHE', N'IsResolved', N'DA_XU_LY');

    DECLARE @RangBuoc TABLE (TenBang SYSNAME, TenCu SYSNAME, TenMoi SYSNAME);
    INSERT INTO @RangBuoc (TenBang, TenCu, TenMoi)
    VALUES
        (N'TAIKHOAN', N'DF_Users_Role', N'DF_TAIKHOAN_VAI_TRO'),
        (N'TAIKHOAN', N'DF_Users_IsLocked', N'DF_TAIKHOAN_BI_KHOA'),
        (N'TAIKHOAN', N'DF_Users_CreatedAt', N'DF_TAIKHOAN_NGAY_TAO'),
        (N'TAIKHOAN', N'CK_Users_Role', N'CK_TAIKHOAN_VAI_TRO'),
        (N'DANHMUC', N'DF_Categories_Order', N'DF_DANHMUC_THU_TU_HIEN_THI'),
        (N'DANHMUC', N'DF_Categories_IsActive', N'DF_DANHMUC_DANG_HOAT_DONG'),
        (N'SANPHAM', N'DF_Products_OldPrice', N'DF_SANPHAM_GIA_CU'),
        (N'SANPHAM', N'DF_Products_Stock', N'DF_SANPHAM_SO_LUONG_TON'),
        (N'SANPHAM', N'DF_Products_Warranty', N'DF_SANPHAM_BAO_HANH'),
        (N'SANPHAM', N'DF_Products_PromoCount', N'DF_SANPHAM_SO_UU_DAI'),
        (N'SANPHAM', N'DF_Products_IsDeal', N'DF_SANPHAM_GIA_SOC'),
        (N'SANPHAM', N'DF_Products_SoldCount', N'DF_SANPHAM_SO_LUONG_DA_BAN'),
        (N'SANPHAM', N'DF_Products_Status', N'DF_SANPHAM_TRANG_THAI'),
        (N'SANPHAM', N'DF_Products_CreatedAt', N'DF_SANPHAM_NGAY_TAO'),
        (N'SANPHAM', N'FK_Products_Categories', N'FK_SANPHAM_DANHMUC'),
        (N'SANPHAM', N'CK_Products_Price', N'CK_SANPHAM_GIA_BAN'),
        (N'SANPHAM', N'CK_Products_Stock', N'CK_SANPHAM_SO_LUONG_TON'),
        (N'KHUYENMAI', N'DF_Promotions_MinOrder', N'DF_KHUYENMAI_DON_TOI_THIEU'),
        (N'KHUYENMAI', N'DF_Promotions_MaxDiscount', N'DF_KHUYENMAI_GIAM_TOI_DA'),
        (N'KHUYENMAI', N'DF_Promotions_Limit', N'DF_KHUYENMAI_GIOI_HAN'),
        (N'KHUYENMAI', N'DF_Promotions_Used', N'DF_KHUYENMAI_LUOT_DA_DUNG'),
        (N'KHUYENMAI', N'DF_Promotions_IsActive', N'DF_KHUYENMAI_DANG_HOAT_DONG'),
        (N'KHUYENMAI', N'CK_Promotions_Type', N'CK_KHUYENMAI_LOAI_GIAM'),
        (N'KHUYENMAI', N'CK_Promotions_Dates', N'CK_KHUYENMAI_THOI_HAN'),
        (N'KHUYENMAI', N'CK_Promotions_Value', N'CK_KHUYENMAI_MUC_GIAM'),
        (N'DONHANG', N'DF_Orders_Payment', N'DF_DONHANG_THANH_TOAN'),
        (N'DONHANG', N'DF_Orders_Discount', N'DF_DONHANG_GIAM_GIA'),
        (N'DONHANG', N'DF_Orders_Status', N'DF_DONHANG_TRANG_THAI'),
        (N'DONHANG', N'DF_Orders_CreatedAt', N'DF_DONHANG_NGAY_TAO'),
        (N'DONHANG', N'DF_Orders_UpdatedAt', N'DF_DONHANG_NGAY_CAP_NHAT'),
        (N'DONHANG', N'FK_Orders_Users', N'FK_DONHANG_TAIKHOAN'),
        (N'CHITIETDONHANG', N'FK_OrderDetails_Orders', N'FK_CHITIETDONHANG_DONHANG'),
        (N'CHITIETDONHANG', N'FK_OrderDetails_Products', N'FK_CHITIETDONHANG_SANPHAM'),
        (N'CHITIETDONHANG', N'CK_OrderDetails_Qty', N'CK_CHITIETDONHANG_SO_LUONG'),
        (N'LICHSUTRANGTHAIDONHANG', N'DF_OrderHistory_At', N'DF_LICHSUTRANGTHAIDONHANG_NGAY_CAP_NHAT'),
        (N'LICHSUTRANGTHAIDONHANG', N'FK_OrderHistory_Orders', N'FK_LICHSUTRANGTHAIDONHANG_DONHANG'),
        (N'LIENHE', N'DF_Contacts_CreatedAt', N'DF_LIENHE_NGAY_TAO'),
        (N'LIENHE', N'DF_Contacts_Resolved', N'DF_LIENHE_DA_XU_LY');

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (
            SELECT 1 FROM @Bang
            WHERE (OBJECT_ID(N'dbo.' + TenCu, N'U') IS NULL AND OBJECT_ID(N'dbo.' + TenMoi, N'U') IS NULL)
               OR (OBJECT_ID(N'dbo.' + TenCu, N'U') IS NOT NULL AND OBJECT_ID(N'dbo.' + TenMoi) IS NOT NULL)
        )
            THROW 50001, N'Thiếu bảng hoặc trùng tên bảng. Không thể đổi tên bảng.', 1;

        DECLARE @TenCu SYSNAME, @TenMoi SYSNAME, @TenDayDu NVARCHAR(776);
        DECLARE ds_bang CURSOR LOCAL STATIC FOR
            SELECT TenCu, TenMoi FROM @Bang WHERE OBJECT_ID(N'dbo.' + TenCu, N'U') IS NOT NULL;

        OPEN ds_bang;
        FETCH NEXT FROM ds_bang INTO @TenCu, @TenMoi;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @TenDayDu = N'dbo.' + QUOTENAME(@TenCu);
            EXEC sys.sp_rename @objname = @TenDayDu, @newname = @TenMoi, @objtype = N'OBJECT';
            FETCH NEXT FROM ds_bang INTO @TenCu, @TenMoi;
        END
        CLOSE ds_bang;
        DEALLOCATE ds_bang;

        IF EXISTS (
            SELECT 1 FROM @Cot
            WHERE (COL_LENGTH(N'dbo.' + TenBang, TenCu) IS NULL AND COL_LENGTH(N'dbo.' + TenBang, TenMoi) IS NULL)
               OR (COL_LENGTH(N'dbo.' + TenBang, TenCu) IS NOT NULL AND COL_LENGTH(N'dbo.' + TenBang, TenMoi) IS NOT NULL)
        )
            THROW 50002, N'Thiếu cột hoặc trùng tên cột. Không thể đổi tên lược đồ.', 1;

        DECLARE @TenBang SYSNAME, @Lenh NVARCHAR(MAX);
        DECLARE @KiemTra TABLE (TenBang SYSNAME, TenCu SYSNAME, TenMoi SYSNAME, DaTat BIT, ChuaKiemTra BIT);
        INSERT INTO @KiemTra (TenBang, TenCu, TenMoi, DaTat, ChuaKiemTra)
            SELECT r.TenBang, r.TenCu, r.TenMoi, c.is_disabled, c.is_not_trusted
            FROM @RangBuoc r
            INNER JOIN sys.check_constraints c
                ON c.object_id = OBJECT_ID(N'dbo.' + r.TenCu)
               AND c.parent_object_id = OBJECT_ID(N'dbo.' + r.TenBang, N'U');

        -- SQL Server yêu cầu gỡ ràng buộc CHECK trước khi đổi tên cột mà nó tham chiếu.
        DECLARE ds_kiem_tra_cu CURSOR LOCAL STATIC FOR SELECT TenBang, TenCu FROM @KiemTra;
        OPEN ds_kiem_tra_cu;
        FETCH NEXT FROM ds_kiem_tra_cu INTO @TenBang, @TenCu;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Lenh = N'ALTER TABLE dbo.' + QUOTENAME(@TenBang) + N' DROP CONSTRAINT ' + QUOTENAME(@TenCu);
            EXEC sys.sp_executesql @Lenh;
            FETCH NEXT FROM ds_kiem_tra_cu INTO @TenBang, @TenCu;
        END
        CLOSE ds_kiem_tra_cu;
        DEALLOCATE ds_kiem_tra_cu;

        DECLARE ds_cot CURSOR LOCAL STATIC FOR
            SELECT TenBang, TenCu, TenMoi FROM @Cot WHERE COL_LENGTH(N'dbo.' + TenBang, TenCu) IS NOT NULL;
        OPEN ds_cot;
        FETCH NEXT FROM ds_cot INTO @TenBang, @TenCu, @TenMoi;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @TenDayDu = N'dbo.' + QUOTENAME(@TenBang) + N'.' + QUOTENAME(@TenCu);
            EXEC sys.sp_rename @objname = @TenDayDu, @newname = @TenMoi, @objtype = N'COLUMN';
            FETCH NEXT FROM ds_cot INTO @TenBang, @TenCu, @TenMoi;
        END
        CLOSE ds_cot;
        DEALLOCATE ds_cot;

        DECLARE ds_rang_buoc CURSOR LOCAL STATIC FOR
            SELECT r.TenCu, r.TenMoi
            FROM @RangBuoc r
            INNER JOIN sys.objects o
                ON o.object_id = OBJECT_ID(N'dbo.' + r.TenCu)
               AND o.parent_object_id = OBJECT_ID(N'dbo.' + r.TenBang, N'U');
        OPEN ds_rang_buoc;
        FETCH NEXT FROM ds_rang_buoc INTO @TenCu, @TenMoi;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @TenDayDu = N'dbo.' + QUOTENAME(@TenCu);
            EXEC sys.sp_rename @objname = @TenDayDu, @newname = @TenMoi, @objtype = N'OBJECT';
            FETCH NEXT FROM ds_rang_buoc INTO @TenCu, @TenMoi;
        END
        CLOSE ds_rang_buoc;
        DEALLOCATE ds_rang_buoc;

        DECLARE @DinhNghia TABLE (Ten SYSNAME, BieuThuc NVARCHAR(500));
        INSERT INTO @DinhNghia (Ten, BieuThuc)
        VALUES
            (N'CK_TAIKHOAN_VAI_TRO', N'(VAI_TRO IN (''Admin'', ''Staff'', ''Customer''))'),
            (N'CK_SANPHAM_GIA_BAN', N'(GIA_BAN >= 0 AND GIA_CU >= 0)'),
            (N'CK_SANPHAM_SO_LUONG_TON', N'(SO_LUONG_TON >= 0)'),
            (N'CK_KHUYENMAI_LOAI_GIAM', N'(LOAI_GIAM_GIA IN (''PERCENT'', ''AMOUNT''))'),
            (N'CK_KHUYENMAI_THOI_HAN', N'(NGAY_KET_THUC >= NGAY_BAT_DAU)'),
            (N'CK_KHUYENMAI_MUC_GIAM', N'( (LOAI_GIAM_GIA = ''PERCENT'' AND MUC_GIAM_GIA > 0 AND MUC_GIAM_GIA <= 100) OR (LOAI_GIAM_GIA = ''AMOUNT'' AND MUC_GIAM_GIA > 0) )'),
            (N'CK_CHITIETDONHANG_SO_LUONG', N'(SO_LUONG > 0)');

        DECLARE @BieuThuc NVARCHAR(500), @DaTat BIT, @ChuaKiemTra BIT;
        DECLARE ds_kiem_tra_moi CURSOR LOCAL STATIC FOR
            SELECT k.TenBang, k.TenMoi, d.BieuThuc, k.DaTat, k.ChuaKiemTra
            FROM @KiemTra k INNER JOIN @DinhNghia d ON d.Ten = k.TenMoi;
        OPEN ds_kiem_tra_moi;
        FETCH NEXT FROM ds_kiem_tra_moi INTO @TenBang, @TenMoi, @BieuThuc, @DaTat, @ChuaKiemTra;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Lenh = N'ALTER TABLE dbo.' + QUOTENAME(@TenBang)
                + CASE WHEN @ChuaKiemTra = 1 THEN N' WITH NOCHECK' ELSE N' WITH CHECK' END
                + N' ADD CONSTRAINT ' + QUOTENAME(@TenMoi) + N' CHECK ' + @BieuThuc;
            EXEC sys.sp_executesql @Lenh;
            IF @DaTat = 1
            BEGIN
                SET @Lenh = N'ALTER TABLE dbo.' + QUOTENAME(@TenBang) + N' NOCHECK CONSTRAINT ' + QUOTENAME(@TenMoi);
                EXEC sys.sp_executesql @Lenh;
            END
            FETCH NEXT FROM ds_kiem_tra_moi INTO @TenBang, @TenMoi, @BieuThuc, @DaTat, @ChuaKiemTra;
        END
        CLOSE ds_kiem_tra_moi;
        DEALLOCATE ds_kiem_tra_moi;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Chỉ tạo bảng và nạp dữ liệu mẫu khi cơ sở dữ liệu trống.
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo'))
BEGIN
BEGIN TRY
    BEGIN TRANSACTION;

-- ============================================================================
-- 1. BẢNG TAIKHOAN (Quản lý tài khoản & phân quyền - UC01, UC02, UC12, UC15)
-- ============================================================================
CREATE TABLE dbo.TAIKHOAN (
    ID_TAIKHOAN INT IDENTITY(1,1) PRIMARY KEY, -- Mã tài khoản
    TEN_DANG_NHAP NVARCHAR(50) NOT NULL UNIQUE, -- Tên đăng nhập
    MA_BAM_MAT_KHAU NVARCHAR(128) NOT NULL, -- Mã băm mật khẩu
    HO_TEN NVARCHAR(100) NOT NULL, -- Họ và tên
    THU_DIEN_TU NVARCHAR(100) NOT NULL UNIQUE, -- Địa chỉ thư điện tử
    SO_DIEN_THOAI NVARCHAR(20) NOT NULL, -- Số điện thoại
    DIA_CHI NVARCHAR(255) NULL, -- Địa chỉ
    VAI_TRO NVARCHAR(20) NOT NULL CONSTRAINT DF_TAIKHOAN_VAI_TRO DEFAULT ('Customer'), -- Vai trò: quản trị viên, nhân viên hoặc khách hàng
    BI_KHOA BIT NOT NULL CONSTRAINT DF_TAIKHOAN_BI_KHOA DEFAULT (0), -- Tài khoản bị khóa
    NGAY_TAO DATETIME NOT NULL CONSTRAINT DF_TAIKHOAN_NGAY_TAO DEFAULT (GETDATE()), -- Thời điểm tạo tài khoản
    CONSTRAINT CK_TAIKHOAN_VAI_TRO CHECK (VAI_TRO IN ('Admin', 'Staff', 'Customer'))
);

-- ============================================================================
-- 2. BẢNG DANHMUC (Quản lý danh mục máy tính & linh kiện - UC03, UC10)
-- ============================================================================
CREATE TABLE dbo.DANHMUC (
    ID_DANHMUC INT IDENTITY(1,1) PRIMARY KEY, -- Mã danh mục
    TEN_DANH_MUC NVARCHAR(100) NOT NULL UNIQUE, -- Tên danh mục
    TEN_RUT_GON NVARCHAR(50) NOT NULL UNIQUE, -- Tên rút gọn dùng trong đường dẫn
    DUONG_DAN_TRANG NVARCHAR(100) NULL, -- Đường dẫn trang danh mục
    DUONG_DAN_BIEU_TUONG NVARCHAR(255) NULL, -- Đường dẫn biểu tượng
    MO_TA NVARCHAR(500) NULL, -- Mô tả danh mục
    THU_TU_HIEN_THI INT NOT NULL CONSTRAINT DF_DANHMUC_THU_TU_HIEN_THI DEFAULT (1), -- Thứ tự hiển thị
    DANG_HOAT_DONG BIT NOT NULL CONSTRAINT DF_DANHMUC_DANG_HOAT_DONG DEFAULT (1) -- Danh mục đang hoạt động
);

-- ============================================================================
-- 3. BẢNG SANPHAM (Quản lý máy tính & linh kiện - UC03, UC04, UC05, UC09)
-- ============================================================================
CREATE TABLE dbo.SANPHAM (
    ID_SANPHAM INT IDENTITY(1,1) PRIMARY KEY, -- Mã định danh sản phẩm
    MA_SAN_PHAM NVARCHAR(30) NOT NULL UNIQUE, -- Mã hàng
    TEN_SAN_PHAM NVARCHAR(250) NOT NULL, -- Tên sản phẩm
    ID_DANHMUC INT NOT NULL, -- Mã danh mục
    THUONG_HIEU NVARCHAR(50) NOT NULL, -- Thương hiệu
    GIA_CU DECIMAL(18,0) NOT NULL CONSTRAINT DF_SANPHAM_GIA_CU DEFAULT (0), -- Giá cũ
    GIA_BAN DECIMAL(18,0) NOT NULL, -- Giá bán hiện tại
    SO_LUONG_TON INT NOT NULL CONSTRAINT DF_SANPHAM_SO_LUONG_TON DEFAULT (0), -- Số lượng tồn kho
    SO_THANG_BAO_HANH INT NOT NULL CONSTRAINT DF_SANPHAM_BAO_HANH DEFAULT (24), -- Số tháng bảo hành
    DUONG_DAN_ANH NVARCHAR(255) NOT NULL, -- Đường dẫn ảnh
    THONG_SO_KY_THUAT NVARCHAR(MAX) NULL, -- Thông số kỹ thuật, phân cách bằng dấu gạch đứng
    MO_TA NVARCHAR(MAX) NULL, -- Mô tả sản phẩm
    SO_UU_DAI INT NOT NULL CONSTRAINT DF_SANPHAM_SO_UU_DAI DEFAULT (2), -- Số ưu đãi hiển thị kèm sản phẩm
    GIA_SOC BIT NOT NULL CONSTRAINT DF_SANPHAM_GIA_SOC DEFAULT (0), -- Sản phẩm thuộc chương trình giá sốc
    SO_LUONG_DA_BAN INT NOT NULL CONSTRAINT DF_SANPHAM_SO_LUONG_DA_BAN DEFAULT (0), -- Số lượng đã bán
    TRANG_THAI NVARCHAR(50) NOT NULL CONSTRAINT DF_SANPHAM_TRANG_THAI DEFAULT (N'Đang kinh doanh'), -- Trạng thái kinh doanh
    NGAY_TAO DATETIME NOT NULL CONSTRAINT DF_SANPHAM_NGAY_TAO DEFAULT (GETDATE()), -- Thời điểm tạo sản phẩm
    CONSTRAINT FK_SANPHAM_DANHMUC FOREIGN KEY (ID_DANHMUC) REFERENCES dbo.DANHMUC(ID_DANHMUC),
    CONSTRAINT CK_SANPHAM_GIA_BAN CHECK (GIA_BAN >= 0 AND GIA_CU >= 0),
    CONSTRAINT CK_SANPHAM_SO_LUONG_TON CHECK (SO_LUONG_TON >= 0)
);

-- ============================================================================
-- 4. BẢNG KHUYENMAI (Quản lý khuyến mãi / Mã giảm giá - UC13, UC16)
-- ============================================================================
CREATE TABLE dbo.KHUYENMAI (
    ID_KHUYENMAI INT IDENTITY(1,1) PRIMARY KEY, -- Mã định danh chương trình
    TEN_KHUYEN_MAI NVARCHAR(150) NOT NULL, -- Tên chương trình
    MA_GIAM_GIA NVARCHAR(50) NOT NULL UNIQUE, -- Mã giảm giá
    LOAI_GIAM_GIA NVARCHAR(20) NOT NULL, -- Cách giảm: theo tỷ lệ phần trăm hoặc số tiền cố định
    MUC_GIAM_GIA DECIMAL(18,0) NOT NULL, -- Mức giảm
    GIA_TRI_DON_TOI_THIEU DECIMAL(18,0) NOT NULL CONSTRAINT DF_KHUYENMAI_DON_TOI_THIEU DEFAULT (0), -- Giá trị đơn tối thiểu
    MUC_GIAM_TOI_DA DECIMAL(18,0) NOT NULL CONSTRAINT DF_KHUYENMAI_GIAM_TOI_DA DEFAULT (0), -- Số tiền giảm tối đa
    GIOI_HAN_SU_DUNG INT NOT NULL CONSTRAINT DF_KHUYENMAI_GIOI_HAN DEFAULT (100), -- Giới hạn lượt dùng
    SO_LUOT_DA_DUNG INT NOT NULL CONSTRAINT DF_KHUYENMAI_LUOT_DA_DUNG DEFAULT (0), -- Số lượt đã dùng
    NGAY_BAT_DAU DATETIME NOT NULL, -- Thời điểm bắt đầu
    NGAY_KET_THUC DATETIME NOT NULL, -- Thời điểm kết thúc
    MO_TA NVARCHAR(500) NULL, -- Mô tả chương trình
    DANG_HOAT_DONG BIT NOT NULL CONSTRAINT DF_KHUYENMAI_DANG_HOAT_DONG DEFAULT (1), -- Chương trình đang hoạt động
    SAN_PHAM_AP_DUNG NVARCHAR(500) NULL, -- Danh sách ID sản phẩm chỉ định cho khuyến mãi COMBO
    CONSTRAINT CK_KHUYENMAI_LOAI_GIAM CHECK (LOAI_GIAM_GIA IN ('PERCENT', 'AMOUNT', 'COMBO')),
    CONSTRAINT CK_KHUYENMAI_THOI_HAN CHECK (NGAY_KET_THUC >= NGAY_BAT_DAU),
    CONSTRAINT CK_KHUYENMAI_MUC_GIAM CHECK (
        (LOAI_GIAM_GIA = 'PERCENT' AND MUC_GIAM_GIA > 0 AND MUC_GIAM_GIA <= 100)
        OR (LOAI_GIAM_GIA IN ('AMOUNT', 'COMBO') AND MUC_GIAM_GIA > 0)
    )
);

-- ============================================================================
-- 5. BẢNG DONHANG (Đơn đặt hàng - UC07, UC08, UC11, UC14)
-- ============================================================================
CREATE TABLE dbo.DONHANG (
    ID_DONHANG INT IDENTITY(1,1) PRIMARY KEY, -- Mã định danh đơn hàng
    MA_DON_HANG NVARCHAR(30) NOT NULL UNIQUE, -- Mã đơn hiển thị cho khách hàng
    ID_TAIKHOAN INT NOT NULL, -- Mã tài khoản đặt hàng
    TEN_NGUOI_NHAN NVARCHAR(100) NOT NULL, -- Tên người nhận
    DIEN_THOAI_NGUOI_NHAN NVARCHAR(20) NOT NULL, -- Số điện thoại người nhận
    DIA_CHI_GIAO_HANG NVARCHAR(300) NOT NULL, -- Địa chỉ giao hàng
    GHI_CHU NVARCHAR(500) NULL, -- Ghi chú đơn hàng
    PHUONG_THUC_THANH_TOAN NVARCHAR(50) NOT NULL CONSTRAINT DF_DONHANG_THANH_TOAN DEFAULT (N'COD - Thanh toán khi nhận hàng'), -- Phương thức thanh toán
    TAM_TINH DECIMAL(18,0) NOT NULL, -- Tiền hàng trước giảm giá
    MA_GIAM_GIA NVARCHAR(50) NULL, -- Mã giảm giá đã áp dụng
    SO_TIEN_GIAM DECIMAL(18,0) NOT NULL CONSTRAINT DF_DONHANG_GIAM_GIA DEFAULT (0), -- Số tiền được giảm
    TONG_TIEN DECIMAL(18,0) NOT NULL, -- Tổng tiền phải trả
    TRANG_THAI_DON_HANG NVARCHAR(50) NOT NULL CONSTRAINT DF_DONHANG_TRANG_THAI DEFAULT (N'Chờ xác nhận'), -- Trạng thái đơn hàng
    NGAY_TAO DATETIME NOT NULL CONSTRAINT DF_DONHANG_NGAY_TAO DEFAULT (GETDATE()), -- Thời điểm đặt hàng
    NGAY_CAP_NHAT DATETIME NOT NULL CONSTRAINT DF_DONHANG_NGAY_CAP_NHAT DEFAULT (GETDATE()), -- Thời điểm cập nhật gần nhất
    CONSTRAINT FK_DONHANG_TAIKHOAN FOREIGN KEY (ID_TAIKHOAN) REFERENCES dbo.TAIKHOAN(ID_TAIKHOAN)
);

-- ============================================================================
-- 6. BẢNG CHITIETDONHANG (Chi tiết đơn hàng - UC07, UC08, UC11, UC14)
-- ============================================================================
CREATE TABLE dbo.CHITIETDONHANG (
    ID_CHITIETDONHANG INT IDENTITY(1,1) PRIMARY KEY, -- Mã dòng chi tiết
    ID_DONHANG INT NOT NULL, -- Mã đơn hàng
    ID_SANPHAM INT NOT NULL, -- Mã định danh sản phẩm
    MA_SAN_PHAM NVARCHAR(30) NOT NULL, -- Mã hàng tại thời điểm đặt
    TEN_SAN_PHAM NVARCHAR(250) NOT NULL, -- Tên sản phẩm tại thời điểm đặt
    DUONG_DAN_ANH NVARCHAR(255) NULL, -- Đường dẫn ảnh sản phẩm
    DON_GIA DECIMAL(18,0) NOT NULL, -- Đơn giá tại thời điểm đặt
    SO_LUONG INT NOT NULL, -- Số lượng đặt mua
    THANH_TIEN DECIMAL(18,0) NOT NULL, -- Thành tiền của dòng
    CONSTRAINT FK_CHITIETDONHANG_DONHANG FOREIGN KEY (ID_DONHANG) REFERENCES dbo.DONHANG(ID_DONHANG) ON DELETE CASCADE,
    CONSTRAINT FK_CHITIETDONHANG_SANPHAM FOREIGN KEY (ID_SANPHAM) REFERENCES dbo.SANPHAM(ID_SANPHAM),
    CONSTRAINT CK_CHITIETDONHANG_SO_LUONG CHECK (SO_LUONG > 0)
);

-- ============================================================================
-- 7. BẢNG LICHSUTRANGTHAIDONHANG (Lịch sử cập nhật trạng thái đơn hàng - UC11)
-- ============================================================================
CREATE TABLE dbo.LICHSUTRANGTHAIDONHANG (
    ID_LICHSU INT IDENTITY(1,1) PRIMARY KEY, -- Mã lượt cập nhật
    ID_DONHANG INT NOT NULL, -- Mã đơn hàng
    TRANG_THAI NVARCHAR(50) NOT NULL, -- Trạng thái sau khi cập nhật
    GHI_CHU NVARCHAR(300) NULL, -- Ghi chú cập nhật
    NGUOI_CAP_NHAT NVARCHAR(100) NULL, -- Tên người cập nhật
    NGAY_CAP_NHAT DATETIME NOT NULL CONSTRAINT DF_LICHSUTRANGTHAIDONHANG_NGAY_CAP_NHAT DEFAULT (GETDATE()), -- Thời điểm cập nhật
    CONSTRAINT FK_LICHSUTRANGTHAIDONHANG_DONHANG FOREIGN KEY (ID_DONHANG) REFERENCES dbo.DONHANG(ID_DONHANG) ON DELETE CASCADE
);

-- ============================================================================
-- 8. BẢNG LIENHE (Liên hệ & Hỗ trợ khách hàng)
-- ============================================================================
CREATE TABLE dbo.LIENHE (
    ID_LIENHE INT IDENTITY(1,1) PRIMARY KEY, -- Mã liên hệ
    HO_TEN NVARCHAR(100) NOT NULL, -- Họ và tên người gửi
    SO_DIEN_THOAI NVARCHAR(20) NOT NULL, -- Số điện thoại người gửi
    THU_DIEN_TU NVARCHAR(100) NOT NULL, -- Địa chỉ thư điện tử
    TIEU_DE NVARCHAR(200) NULL, -- Tiêu đề liên hệ
    NOI_DUNG NVARCHAR(MAX) NOT NULL, -- Nội dung liên hệ
    NGAY_TAO DATETIME NOT NULL CONSTRAINT DF_LIENHE_NGAY_TAO DEFAULT (GETDATE()), -- Thời điểm gửi
    DA_XU_LY BIT NOT NULL CONSTRAINT DF_LIENHE_DA_XU_LY DEFAULT (0) -- Liên hệ đã được xử lý
);

-- ============================================================================
-- DỮ LIỆU MẪU
-- Mật khẩu mặc định '123456' băm SHA-256:
-- 8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92
-- ============================================================================

INSERT INTO dbo.TAIKHOAN (TEN_DANG_NHAP, MA_BAM_MAT_KHAU, HO_TEN, THU_DIEN_TU, SO_DIEN_THOAI, DIA_CHI, VAI_TRO, BI_KHOA)
VALUES
(N'admin', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Quản Trị Viên Hệ Thống', N'admin@pcmcomputer.vn', N'0366258142', N'83-85 Thái Hà, Đống Đa, Hà Nội', N'Admin', 0),
(N'staff', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Văn Nhân Viên', N'staff@pcmcomputer.vn', N'0879979997', N'83A Cửu Long, Quận 10, TP.HCM', N'Staff', 0),
(N'staff2', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Trần Thị Tư Vấn', N'tuvan@pcmcomputer.vn', N'0912345678', N'83-85 Thái Hà, Đống Đa, Hà Nội', N'Staff', 0),
(N'khachhang', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Lê Hoàng Khách Hàng', N'khachhang@gmail.com', N'0987654321', N'Số 12 Cầu Giấy, Phường Quan Hoa, Cầu Giấy, Hà Nội', N'Customer', 0),
(N'minhanh', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Phạm Minh Anh', N'minhanh@gmail.com', N'0905112233', N'45 Nguyễn Thị Minh Khai, Quận 1, TP.HCM', N'Customer', 0),
(N'userlocked', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Tài Khoản Vi Phạm', N'locked@gmail.com', N'0933445566', N'Hà Nội', N'Customer', 1);

-- Danh mục sản phẩm khớp với trình đơn và thanh bên của PCM Computer
INSERT INTO dbo.DANHMUC (TEN_DANH_MUC, TEN_RUT_GON, DUONG_DAN_TRANG, DUONG_DAN_BIEU_TUONG, MO_TA, THU_TU_HIEN_THI, DANG_HOAT_DONG)
VALUES
(N'Laptop Gaming - Đồ Họa', N'gaming-laptops', N'MayTinhXachTayChoiGame.aspx', N'./BieuTuong/cat.png', N'Laptop cấu hình cao chuyên game và thiết kế đồ họa 3D, render', 1, 1),
(N'Laptop - Máy Tính Xách Tay', N'laptops', N'MayTinhXachTay.aspx', N'./BieuTuong/laptop.png', N'Laptop văn phòng, học tập mỏng nhẹ, pin bền bỉ', 2, 1),
(N'PC Gaming - Học Tập', N'gaming-pcs', N'MayTinhChoiGame.aspx', N'./BieuTuong/pcgaming.png', N'Bộ máy tính PC Gaming chiến mọi tựa game Esports & AAA', 3, 1),
(N'PC Đồ Họa, Thiết Kế, AI', N'workstations', N'MayTram.aspx', N'./BieuTuong/pcdohoa.png', N'Máy trạm Workstation chuyên Render, dựng phim, chạy mô hình AI', 4, 1),
(N'PC Văn Phòng - Làm Việc', N'office-pcs', N'MayTinhVanPhong.aspx', N'./BieuTuong/pcvanphong.png', N'Máy tính để bàn & Mini PC tối ưu cho doanh nghiệp, văn phòng', 5, 1),
(N'Linh Kiện Máy Tính', N'components', N'LinhKien.aspx', N'./BieuTuong/linhkien.png', N'CPU, VGA Card màn hình, Mainboard, RAM, SSD, Nguồn PSU chính hãng', 6, 1),
(N'Màn Hình, Máy In', N'monitors-printers', N'ManHinhMayIn.aspx', N'./BieuTuong/manghinh.png', N'Màn hình Gaming tần số quét cao, màn hình đồ họa chuẩn màu, máy in', 7, 1),
(N'Bàn Phím, Chuột - Gaming', N'keyboards-mice', N'BanPhimChuot.aspx', N'./BieuTuong/banphimchuot.png', N'Bàn phím cơ, chuột gaming, tay cầm & máy chơi game cầm tay', 8, 1),
(N'Phụ Kiện Laptop, PC, Khác', N'accessories', N'PhuKien.aspx', N'./BieuTuong/phukien.png', N'Balo, đế tản nhiệt, cáp chuyển đổi, hub USB-C và phụ kiện PC', 9, 1),
(N'Loa, Tai Nghe, Webcam, Tivi', N'audio-video', N'AmThanhHinhAnh.aspx', N'./BieuTuong/loa.png', N'Tai nghe gaming, loa vi tính, webcam hội nghị trực tuyến', 10, 1),
(N'Cooling, Tản Nhiệt', N'cooling', N'TanNhiet.aspx', N'./BieuTuong/tannhiet.png', N'Tản nhiệt nước AIO, tản nhiệt khí CPU, quạt fan case RGB', 11, 1),
(N'Thiết Bị Mạng, Camera', N'networking-cameras', N'ThietBiMangCamera.aspx', N'./BieuTuong/Thietbimang.png', N'Router WiFi 6, bộ phát Mesh, Switch mạng và Camera an ninh', 12, 1),
(N'Điện Thoại & Máy Chơi Game', N'phones', N'DienThoai.aspx', N'./BieuTuong/cat.png', N'Thiết bị di động thông minh và máy chơi game cầm tay cao cấp', 13, 1),
(N'Đồng Hồ Thông Minh', N'watches', N'DongHoThongMinh.aspx', N'./BieuTuong/phukien.png', N'Đồng hồ thông minh theo dõi sức khỏe, thể thao', 14, 1);

-- Sản phẩm phong phú (Sử dụng hình ảnh thực tế trong thư mục ./anh pc/)
INSERT INTO dbo.SANPHAM (
    MA_SAN_PHAM, TEN_SAN_PHAM, ID_DANHMUC, THUONG_HIEU, GIA_CU, GIA_BAN, SO_LUONG_TON, SO_THANG_BAO_HANH,
    DUONG_DAN_ANH, THONG_SO_KY_THUAT, MO_TA, SO_UU_DAI, GIA_SOC, SO_LUONG_DA_BAN, TRANG_THAI
)
VALUES
-- 1. Laptop Gaming - Đồ Họa (CategoryId = 1)
(N'NBGI0099', N'Laptop Gigabyte AORUS 16X 9KG-43VNC54SH (Intel Core i7-13650HX | RTX 4060 | 16 inch WQXGA | 16GB | 1TB | Win 11 | Xám)',
 1, N'Gigabyte', 32390000, 31990000, 8, 24, N'./anh pc/lap1.jpg',
 N'CPU: Intel Core i7-13650HX (14 nhân 20 luồng, Turbo 4.9GHz) | VGA: NVIDIA GeForce RTX 4060 8GB GDDR6 (MUX Switch) | RAM: 16GB DDR5 4800MHz (Nâng cấp tối đa 64GB) | Ổ cứng: 1TB PCIe Gen4x4 NVMe SSD | Màn hình: 16 inch WQXGA (2560x1600) 165Hz, 100% sRGB, Pantone Validated | Pin: 99Wh | Trọng lượng: 2.3 kg | HĐH: Windows 11 Home bản quyền',
 N'Laptop Gaming cao cấp dòng AORUS 16X sở hữu thiết kế chuẩn Esports, tản nhiệt WINDFORCE Infinity mát mẻ và màn hình 16:10 viền siêu mỏng.',
 3, 1, 15, N'Đang kinh doanh'),

(N'NBGI0049', N'Laptop Gigabyte Gaming A16 (Core i5-13420H | RTX 4050 6GB | 16GB DDR5 | 512GB SSD | 16 inch WUXGA 165Hz)',
 1, N'Gigabyte', 28990000, 22490000, 12, 24, N'./anh pc/lap_giga.jpg',
 N'CPU: Intel Core i5-13420H (8 nhân 12 luồng, tới 4.6GHz) | VGA: NVIDIA GeForce RTX 4050 6GB GDDR6 | RAM: 16GB DDR5 | Ổ cứng: 512GB PCIe Gen4x4 NVMe SSD | Màn hình: 16 inch WUXGA (1920x1200) IPS 165Hz | Pin: 76Wh',
 N'Laptop Gigabyte Gaming A16 sở hữu chip Intel Core i5-13420H kết hợp RTX 4050 6GB và pin 76Wh bền bỉ, chiến mượt game Esport và đồ họa.',
 3, 1, 24, N'Đang kinh doanh'),

(N'NBAS1483', N'Laptop ASUS Gaming V16 V3607VM-RP044W (Intel Core 7 240H | RTX 5060 | 16GB DDR5 | 1TB SSD | 16 inch WUXGA 144Hz)',
 1, N'ASUS', 37300000, 32990000, 6, 24, N'./anh pc/lap_asus.jpg',
 N'CPU: Intel Core 7 240H | VGA: NVIDIA GeForce RTX 5060 | RAM: 16GB DDR5 SO-DIMM | Ổ cứng: 1TB M.2 NVMe PCIe 4.0 SSD | Màn hình: 16 inch WUXGA (1920x1200) IPS 16:10 144Hz | Phím tắt: Copilot | HĐH: Windows 11 Home',
 N'Laptop ASUS Gaming V16 V3607VM-RP044W thế hệ mới trang bị Intel Core 7 240H và GPU RTX 5060 mạnh mẽ, đạt chuẩn độ bền quân sự MIL-STD-810H.',
 4, 1, 19, N'Đang kinh doanh'),

(N'NBMS0301', N'Laptop ASUS Zenbook A14 UX3407QA-QD299WS (Snapdragon X Plus | 16GB LPDDR5X | 512GB SSD | 14 inch Lumina OLED)',
 2, N'ASUS', 28990000, 25990000, 9, 24, N'./anh pc/lap3.jpg',
 N'CPU: Qualcomm Snapdragon X Plus X1P-26-100 | GPU: Qualcomm Adreno | RAM: 16GB LPDDR5X | Ổ cứng: 512GB M.2 NVMe PCIe 4.0 SSD | Màn hình: 14 inch Lumina OLED FHD 60Hz | Chuẩn: Copilot+ PC | HĐH: Windows 11 Home',
 N'ASUS Zenbook A14 siêu mỏng nhẹ chuẩn Copilot+ PC với màn hình Lumina OLED 14 inch rực rỡ và thời lượng pin ấn tượng cả ngày.',
 2, 1, 14, N'Đang kinh doanh'),

(N'NBAS1990', N'Laptop MSI Stealth 16 AI+ Copilot+PC (Intel Core Ultra 9 | RTX 5070 8GB | 32GB DDR5 | 1TB SSD | 16 inch QHD+ 240Hz)',
 1, N'MSI', 60990000, 59990000, 4, 24, N'./anh pc/lap5.jpg',
 N'CPU: Intel Core Ultra 9 | VGA: NVIDIA GeForce RTX 5070 8GB GDDR7 | RAM: 32GB DDR5 | Ổ cứng: 1TB NVMe PCIe Gen4 SSD | Màn hình: 16 inch QHD+ 240Hz | Âm thanh: Dynaudio | Chuẩn: Copilot+ PC',
 N'Siêu phẩm MSI Stealth đạt giải PCWorld Best of CES 2025, thiết kế mỏng nhẹ cao cấp với loa Dynaudio và sức mạnh AI vượt trội.',
 4, 1, 7, N'Đang kinh doanh'),

-- 2. Laptop - Máy Tính Xách Tay (CategoryId = 2)
(N'NBAC0403', N'Laptop Acer Aspire 5 A514-56P-55K5 NX.KHRSV.003 (Core i5-1335U | 16GB LPDDR5 | 512GB SSD | 14 inch WUXGA IPS | Win 11)',
 2, N'Acer', 16990000, 12990000, 18, 12, N'./anh pc/lap_acer.jpg',
 N'CPU: Intel Core i5-1335U (10 nhân 12 luồng, tiết kiệm điện) | VGA: Intel Iris Xe Graphics | RAM: 16GB Onboard LPDDR5 4800MHz | Ổ cứng: 512GB PCIe NVMe SSD | Màn hình: 14 inch WUXGA (1920x1200) IPS Acer ComfyView | Trọng lượng: 1.48 kg | Vỏ: Hợp kim nhôm sang trọng | HĐH: Windows 11 Home',
 N'Mẫu laptop văn phòng - sinh viên bán chạy hàng đầu với màn hình tỉ lệ 16:10 sắc nét, sẵn 16GB RAM đa nhiệm mượt mà.',
 2, 1, 31, N'Đang kinh doanh'),

(N'NBDE0512', N'Laptop Dell Inspiron 15 3530 N5I7240W1 (Core i7-1355U | 16GB RAM | 512GB SSD | 15.6 inch FHD 120Hz | Win 11 + Office)',
 2, N'Dell', 21990000, 19490000, 10, 12, N'./anh pc/lap_dell_inspiron.jpg',
 N'CPU: Intel Core i7-1355U (12MB Cache, up to 5.0 GHz) | VGA: Intel Iris Xe Graphics | RAM: 16GB DDR4 3200MHz (2 khe) | Ổ cứng: 512GB M.2 PCIe NVMe SSD | Màn hình: 15.6 inch FHD (1920x1080) 120Hz 250 nits WVA Anti-Glare | Phần mềm: Windows 11 Home + Office Home & Student vĩnh viễn',
 N'Laptop Dell Inspiron 15 3530 độ bền chuẩn doanh nghiệp, màn hình 120Hz mượt mà kèm bản quyền Office vĩnh viễn.',
 2, 0, 16, N'Đang kinh doanh'),

-- 3. PC Gaming - Học Tập (CategoryId = 3)
(N'PCAPT0199', N'PC ULTRA GAMING AI - PCAP TITAN (Intel Core i5-12400F | RTX 4060 8GB | 16GB RAM | 500GB NVMe SSD | PSU 650W)',
 3, N'PCM Build', 28000000, 25399000, 10, 36, N'./anh pc/pc8.jpg',
 N'CPU: Intel Core i5-12400F (6 nhân 12 luồng, up to 4.4GHz) | Mainboard: B760M DDR4 chính hãng | RAM: 16GB (2x8GB) DDR4 3200MHz Tản nhiệt thép | VGA: GeForce RTX 4060 8GB GDDR6 Dual Fan | SSD: 500GB PCIe Gen4 NVMe M.2 | Nguồn: 650W 80 Plus Bronze | Vỏ case: Gaming Bể Cá Kính Cường Lực + 4 Fan ARGB',
 N'Cấu hình PC Gaming quốc dân tối ưu hiệu năng/giá thành, chiến mượt Cyberpunk 2077, Black Myth: Wukong, Valorant, CS2 ở mức thiết lập cao.',
 3, 0, 28, N'Đang kinh doanh'),

(N'PCGM0205', N'PC PCM DRAGON BALL EDITION (Intel Core i5-13400F | RTX 3060 12GB | 16GB RAM | 512GB SSD | Tản Khí ARGB)',
 3, N'PCM Build', 21500000, 18990000, 7, 36, N'./anh pc/pc2.jpg',
 N'CPU: Intel Core i5-13400F (10 nhân 16 luồng, tới 4.6GHz) | Mainboard: ASUS Prime B760M-A | RAM: 16GB DDR4 3200MHz | VGA: Gigabyte RTX 3060 12GB GDDR6 (VRAM lớn làm đồ họa & AI tốt) | SSD: 512GB NVMe | Nguồn: 650W 80 Plus | Case: Gaming Mid-Tower LED RGB',
 N'Bộ PC Gaming & Học tập đa năng với card RTX 3060 bản 12GB VRAM cực kỳ phù hợp cho cả chơi game lẫn chạy Stable Diffusion, Premiere.',
 3, 0, 12, N'Đang kinh doanh'),

(N'PCGM0208', N'PC PCM WHITE SNOW ARGB (AMD Ryzen 5 7600 | RTX 4060 Ti 8GB | 32GB DDR5 | 1TB NVMe Gen4)',
 3, N'PCM Build', 31990000, 28490000, 5, 36, N'./anh pc/pc3.jpg',
 N'CPU: AMD Ryzen 5 7600 (6 nhân 12 luồng, tới 5.1GHz, Socket AM5) | Mainboard: B650M AORUS Elite AX | RAM: 32GB (2x16GB) DDR5 6000MHz RGB White | VGA: RTX 4060 Ti 8GB White Edition | SSD: 1TB PCIe 4.0 NVMe | Tản nhiệt: Nước AIO 240mm White ARGB | Nguồn: 750W 80 Plus Gold',
 N'Bộ PC Full Trắng tuyệt đẹp trên nền tảng AMD AM5 DDR5 mới nhất, dễ dàng nâng cấp về sau.',
 4, 0, 9, N'Đang kinh doanh'),

(N'PCGM0215', N'PC PCM ESPORTS PRO (Intel Core i3-12100F | GTX 1660 Super 6GB | 16GB RAM | 512GB SSD)',
 3, N'PCM Build', 12990000, 10890000, 15, 36, N'./anh pc/pc4.jpg',
 N'CPU: Intel Core i3-12100F (4 nhân 8 luồng, 4.3GHz) | Mainboard: H610M-E DDR4 | RAM: 16GB DDR4 3200MHz | VGA: GTX 1660 Super 6GB GDDR6 | SSD: 512GB NVMe M.2 | Nguồn: 550W CST | Case: Xigmatek 3 Fan LED',
 N'Cấu hình tiết kiệm cho học sinh - sinh viên học tập lập trình, chỉnh sửa ảnh nhẹ nhàng và chơi mượt Liên Minh Huyền Thoại, FIFA Online 4.',
 2, 0, 22, N'Đang kinh doanh'),

-- 4. PC Đồ Họa, Thiết Kế, AI (CategoryId = 4)
(N'PCI0212', N'PC ULTRA GAMING AI - PCAP TITAN PRO (Core i7-14700K | RTX 4070 Ti SUPER 16GB | 32GB DDR5 | 1TB SSD)',
 4, N'PCM Build', 45999000, 41990000, 5, 36, N'./anh pc/pc1.png',
 N'CPU: Intel Core i7-14700K (20 nhân 28 luồng, tới 5.6GHz) | Mainboard: Z790 AORUS Elite AX | RAM: 32GB (2x16GB) DDR5 6000MHz | VGA: NVIDIA GeForce RTX 4070 Ti SUPER 16GB GDDR6X | SSD: 1TB Samsung 990 PRO PCIe 4.0 NVMe | Tản nhiệt: AIO 360mm Display LCD | Nguồn: 850W 80 Plus Gold ATX 3.0',
 N'Máy trạm Workstation chuyên nghiệp phục vụ huấn luyện mô hình AI/Deep Learning, dựng hình 3Ds Max, V-Ray, Lumion, Blender và dựng phim 4K/8K.',
 4, 0, 11, N'Đang kinh doanh'),

(N'PCWS0302', N'PC WORKSTATION CREATOR 3D (Intel Core i9-14900K | RTX 4080 SUPER 16GB | 64GB DDR5 | 2TB Gen4 SSD)',
 4, N'PCM Build', 68900000, 63500000, 3, 36, N'./anh pc/pc5.jpg',
 N'CPU: Intel Core i9-14900K (24 nhân 32 luồng, tới 6.0GHz) | Mainboard: ASUS ProArt Z790-CREATOR WIFI | RAM: 64GB (2x32GB) DDR5 6000MHz | VGA: RTX 4080 SUPER 16GB GDDR6X | SSD: 2TB NVMe Gen4 (7400MB/s) | Tản nhiệt: AIO 360mm Cao Cấp | Nguồn: 1000W 80 Plus Platinum',
 N'Đỉnh cao máy trạm đồ họa kiến trúc và AI Studio, đảm bảo vận hành liên tục 24/7 với linh kiện chuẩn Workstation.',
 4, 0, 5, N'Đang kinh doanh'),

-- 5. PC Văn Phòng - Làm Việc (CategoryId = 5)
(N'PCIT0122', N'Bộ Mini PC ASUS NUC13 PRO Tall NUC13ANHH5 (Intel Core i5-1340P | 16GB DDR4 | 512GB NVMe | Wi-Fi 6E)',
 5, N'ASUS', 11290000, 99890000 / 10, 14, 36, N'./anh pc/minipc.jpg',
 N'CPU: Intel Core i5-1340P (12 nhân 16 luồng, tới 4.6GHz) | Đồ họa: Intel Iris Xe Graphics hỗ trợ xuất 4 màn hình 4K | RAM: 16GB DDR4 3200MHz | Ổ cứng: 512GB M.2 PCIe Gen4 SSD | Kết nối: 2x Thunderbolt 4, 2x HDMI 2.1, LAN 2.5GbE, Wi-Fi 6E | Kích thước: Siêu nhỏ gọn 117 x 112 x 54 mm (Gắn sau màn hình VESA)',
 N'Bộ Mini PC ASUS NUC 13 Pro nhỏ gọn trong lòng bàn tay, tiết kiệm điện năng tối đa và vận hành êm ái cho văn phòng hiện đại.',
 1, 0, 17, N'Đang kinh doanh'),

(N'PCOF0105', N'PC Văn Phòng PCM OFFICE PRO S1 (Intel Core i5-12400 | 16GB RAM | 512GB NVMe SSD | Wifi)',
 5, N'PCM Build', 10500000, 8990000, 20, 36, N'./anh pc/pc6.jpg',
 N'CPU: Intel Core i5-12400 (Có đồ họa tích hợp Intel UHD 730) | Mainboard: ASUS H610M-K D4 | RAM: 16GB DDR4 3200MHz | SSD: 512GB M.2 NVMe | Nguồn: 450W Công suất thực | Vỏ case: Văn phòng nhỏ gọn mát mẻ kèm thu Wi-Fi',
 N'Giải pháp máy tính văn phòng bền bỉ cho kế toán, nhân sự, bán hàng, khởi động Windows trong 5 giây.',
 2, 0, 35, N'Đang kinh doanh'),

-- 6. Linh Kiện Máy Tính (CategoryId = 6)
(N'VGGI0324', N'VGA Gigabyte GeForce RTX 3060 WINDFORCE OC 12GB (GDDR6 | 192-bit | Dual Fan)',
 6, N'Gigabyte', 8999000, 7999000, 16, 36, N'./anh pc/vga.jpg',
 N'GPU: NVIDIA GeForce RTX 3060 | Bộ nhớ VRAM: 12GB GDDR6 | Bus bộ nhớ: 192-bit | Xung nhịp Boost: 1792 MHz | Số nhân CUDA: 3584 | Tản nhiệt: WINDFORCE 2X với 2 quạt 90mm quay đảo chiều | Cổng xuất hình: 2x DisplayPort 1.4a, 2x HDMI 2.1 | Nguồn khuyến nghị: 550W (1 đầu 8-pin)',
 N'Card màn hình quốc dân Gigabyte RTX 3060 12GB OC sở hữu dung lượng VRAM 12GB cực lớn, hoạt động mát mẻ và bền bỉ.',
 2, 0, 42, N'Đang kinh doanh'),

(N'CPIN1490', N'CPU Intel Core i9-14900K (24 Nhân 32 Luồng | Up to 6.0GHz | 36MB Cache | Socket LGA1700)',
 6, N'Intel', 16490000, 14690000, 11, 36, N'./anh pc/cpu_i9.jpg',
 N'Số nhân / Số luồng: 24 Nhân (8 P-core + 16 E-core) / 32 Luồng | Xung nhịp tối đa: 6.0 GHz (Thermal Velocity Boost) | Bộ nhớ đệm: 36MB Intel Smart Cache | Đồ họa tích hợp: Intel UHD Graphics 770 | Hỗ trợ RAM: DDR5 5600MHz & DDR4 3200MHz | Điện năng TDP: 125W (Max Turbo 253W) | Socket: FCLGA1700',
 N'Bộ vi xử lý Intel Core i9-14900K mở khóa hệ số nhân, mang lại tốc độ xung nhịp lên tới 6.0GHz cho trải nghiệm gaming và sáng tạo nội dung đỉnh cao.',
 2, 0, 18, N'Đang kinh doanh'),

(N'CPIN1340', N'CPU Intel Core i5-13400F (10 Nhân 16 Luồng | Up to 4.6GHz | 20MB Cache | LGA1700)',
 6, N'Intel', 5890000, 4890000, 25, 36, N'./anh pc/cpu.jpg',
 N'Số nhân / Số luồng: 10 Nhân (6 P-core + 4 E-core) / 16 Luồng | Xung nhịp Turbo: 4.6 GHz | Bộ nhớ đệm: 20MB Intel Smart Cache | Hỗ trợ bộ nhớ: DDR4-3200 / DDR5-4800 | Điện năng cơ bản: 65W | Kèm quạt tản nhiệt Intel Laminar RM1 trong hộp',
 N'Vi xử lý tầm trung đáng mua nhất cho các cấu hình PC Gaming và đồ họa phổ thông.',
 1, 0, 39, N'Đang kinh doanh'),

(N'VGAS4060', N'VGA ASUS Dual GeForce RTX 4060 OC Edition 8GB GDDR6 (DLSS 3 | Axial-tech Fan)',
 6, N'ASUS', 9690000, 8490000, 14, 36, N'./anh pc/vga_asus_4060.jpg',
 N'GPU: NVIDIA GeForce RTX 4060 | VRAM: 8GB GDDR6 128-bit | Nhân CUDA: 3072 | Xung nhịp OC Mode: 2535 MHz | Công nghệ: DLSS 3, Ray Tracing thế hệ 3, NVIDIA Reflex | Quạt: 2x Axial-tech với chế độ 0dB | Nguồn đề xuất: 550W',
 N'Card đồ họa kiến trúc Ada Lovelace tiết kiệm điện năng, hiệu năng Ray Tracing và Frame Generation vượt trội.',
 2, 0, 27, N'Đang kinh doanh'),

-- 7. Màn Hình, Máy In (CategoryId = 7)
(N'MOSS0148', N'Màn Hình Đồ Họa SAMSUNG ViewFinity S8 LS27B800 (27 inch | 4K UHD | IPS | 98% DCI-P3 | USB-C 90W)',
 7, N'Samsung', 8589000, 7689000, 9, 24, N'./anh pc/monitor_ss.jpg',
 N'Kích thước: 27 inch Phẳng | Độ phân giải: 4K UHD (3840 x 2160) | Tấm nền: IPS chống chói Matte Display | Độ phủ màu: 98% DCI-P3, Pantone Validated, HDR400 | Cổng kết nối: USB-C (Sạc 90W + Truyền hình ảnh), HDMI 2.0, DisplayPort 1.4, Hub USB 3.0, cổng LAN RJ45 | Chân đế: Công thái học nâng hạ, xoay dọc Pivot',
 N'Màn hình đồ họa chuyên nghiệp Samsung ViewFinity S8 4K chuẩn màu Pantone, tích hợp cổng USB-C 90W cực tiện lợi cho MacBook và Laptop cao cấp.',
 4, 0, 21, N'Đang kinh doanh'),

(N'MOSS0185', N'Màn Hình Gaming SAMSUNG Odyssey OLED G9 G93SC (49 inch | Dual QHD 5120x1440 | OLED 240Hz | 0.03ms)',
 7, N'Samsung', 39989000, 28449000, 4, 24, N'./anh pc/man1.jpg',
 N'Kích thước: 49 inch Siêu rộng tỉ lệ 32:9 Cong 1800R | Độ phân giải: Dual QHD (5120 x 1440) tương đương 2 màn 27 inch 2K ghép lại | Tấm nền: Quantum Dot OLED | Tần số quét: 240Hz | Thời gian phản hồi: 0.03ms (GtG) | Độ phủ màu: 99% DCI-P3, DisplayHDR True Black 400 | Kết nối: DisplayPort 1.4, HDMI 2.1, Micro HDMI, USB Hub',
 N'Tuyệt tác màn hình cong siêu rộng 49 inch OLED 240Hz mang lại không gian hiển thị choáng ngợp cho Sim Racing, Gaming và đa nhiệm.',
 4, 0, 8, N'Đang kinh doanh'),

-- 8. Bàn Phím, Chuột - Gaming / Máy chơi game (CategoryId = 8)
(N'NBAS1535', N'Máy Chơi Game Cầm Tay ASUS ROG Xbox Ally (AMD Ryzen Z2 A | 16GB LPDDR5 | 512GB SSD | 7 inch FHD 120Hz)',
 13, N'ASUS', 14990000, 13490000, 8, 24, N'./anh pc/rog_ally.jpg',
 N'Vi xử lý: AMD Ryzen Z2 A | RAM: 16GB LPDDR5 | Ổ cứng: 512GB PCIe 4.0 NVMe SSD | Màn hình: 7 inch FHD 120Hz cảm ứng | Pin: 60Wh | Trải nghiệm: Xbox Experience & Windows 11',
 N'Máy chơi game cầm tay ASUS ROG Xbox Ally thiết kế công thái học cầm nắm thoải mái, pin 60Wh chiến mượt mọi tựa game.',
 1, 0, 19, N'Đang kinh doanh'),

-- 9. Các sản phẩm và phụ kiện công nghệ (Khai thác 100% hình ảnh trong ./anh pc/)
(N'ACCP0101', N'Bộ Hub Chuyển Đổi Đa Năng PCM Type-C 8-in-1 (HDMI 4K, LAN 1Gbps, PD 100W, USB 3.0)',
 9, N'PCM', 1590000, 1190000, 30, 12, N'./anh pc/acc_hub.jpg',
 N'Chất liệu: Hợp kim nhôm CNC tản nhiệt nhanh | Cổng kết nối: 1x HDMI 4K@60Hz, 1x RJ45 Gigabit LAN, 3x USB-A 3.2, 1x USB-C PD 100W, Khe thẻ SD/MicroSD | Tương thích: Laptop Windows, MacBook, ROG Ally, iPad',
 N'Phụ kiện mở rộng kết nối toàn diện cho Laptop mỏng nhẹ và máy chơi game cầm tay.',
 1, 0, 26, N'Đang kinh doanh'),

(N'ACST0102', N'Giá Đỡ Laptop Nhôm PCM Stand Pro Xoay 360 Độ (Hợp Kim Nhôm CNC, Đệm Silicon Chống Trầy)',
 9, N'PCM', 450000, 320000, 85, 12, N'./anh pc/acc_stand.jpg',
 N'Chất liệu: Hợp kim nhôm nguyên khối cắt CNC | Khả năng xoay: 360 độ linh hoạt | Tương thích: Laptop và máy tính bảng từ 10 - 17.3 inch | Tải trọng: Lên đến 10kg | Đệm silicon: Chống trơn trượt và chống trầy xước',
 N'Giá đỡ laptop công thái học cao cấp giúp điều chỉnh độ cao góc nhìn chuẩn, giảm mỏi cổ vai gáy và hỗ trợ tản nhiệt đáy máy tối ưu.',
 1, 0, 42, N'Đang kinh doanh'),

(N'AUDV0102', N'Loa Vi Tính Edifier R1280DB Bluetooth Vỏ Gỗ Cao Cấp (Công Suất 42W RMS | Cổng Optical & Coaxial)',
 10, N'Edifier', 2590000, 2190000, 25, 24, N'./anh pc/speaker_edifier.jpg',
 N'Công suất tổng: 42W RMS | Củ loa: Bass 4 inch, Treble lụa 13mm | Kết nối: Bluetooth 5.0, Optical, Coaxial, Dual RCA AUX | Điều khiển: Núm chỉnh Bass/Treble/Volume bên hông và Remote điều khiển từ xa',
 N'Mẫu loa để bàn vỏ gỗ acoustic sang trọng, âm trầm sâu lắng và âm cao trong trẻo cho không gian làm việc giải trí.',
 2, 0, 38, N'Đang kinh doanh'),

(N'AUDH0101', N'Tai Nghe Gaming Kingston HyperX Cloud II Red 7.1 Virtual Surround (Khung Nhôm Siêu Bền, Mic Khử Ồn)',
 10, N'HyperX', 2490000, 1890000, 35, 24, N'./anh pc/headset_hyperx.jpg',
 N'Màng loa: Driver Dynamic 53mm với nam châm đất hiếm Neodymium | Âm thanh: Âm vòm ảo 7.1 thông qua soundcard USB rời | Đệm tai: Mút hoạt tính bọc da cao cấp | Microphone: Định hướng có thể tháo rời, lọc tạp âm',
 N'Dòng tai nghe huyền thoại được giới game thủ và streamer ưa chuộng nhờ chất âm trung thực, khả năng định vị tiếng bước chân chuẩn xác.',
 1, 0, 65, N'Đang kinh doanh'),

(N'AUDW0103', N'Webcam Logitech C922 Pro Stream Full HD 1080p 60fps (Kèm Chân Tripod Để Bàn, 2 Mic Lọc Ồn)',
 10, N'Logitech', 2690000, 2090000, 30, 24, N'./anh pc/webcam_logi.jpg',
 N'Độ phân giải video: Full HD 1080p ở 30fps hoặc 720p siêu mượt ở 60fps | Ống kính: Kính Full HD tự động lấy nét Autofocus | Góc nhìn: 78 độ | Âm thanh: 2 mic thu đa hướng lọc tạp âm | Phụ kiện: Chân Tripod mini',
 N'Webcam chuyên dụng dành cho streamer và họp trực tuyến chuyên nghiệp, tự động cân bằng sáng trong điều kiện thiếu sáng.',
 1, 0, 38, N'Đang kinh doanh'),

(N'COOL0103', N'Tản Nhiệt Nước AIO NZXT Kraken Elite 360 RGB White LCD (Màn Hình 2.36 inch | 3 Fan 120mm)',
 11, N'NZXT', 7890000, 6990000, 15, 72, N'./anh pc/aio_nzxt.jpg',
 N'Kích thước Radiator: 360mm nhôm nguyên khối màu trắng | Màn hình: LCD 2.36 inch độ phân giải 640x640, hiển thị GIF và nhiệt độ thời gian thực | Quạt: 3x F120 RGB Core Fans | Bơm: Asetek 7th Gen tốc độ 2800 RPM',
 N'Tuyệt tác tản nhiệt nước AIO cao cấp nhất của NZXT, màn hình LCD tùy biến ảnh động độc đáo và hiệu năng làm mát đỉnh cao.',
 3, 1, 22, N'Đang kinh doanh'),

(N'COOL0104', N'Tản Nhiệt Khí DeepCool AG620 ARGB Dual Tower (6 Ống Đồng, 2 Quạt 120mm PWM, TDP 260W)',
 11, N'DeepCool', 1150000, 890000, 40, 24, N'./anh pc/cooler_air.jpg',
 N'Số ống dẫn nhiệt: 6 ống đồng D6mm mạ niken | Quạt làm mát: 2x 120mm Hydro Bearing PWM (300-1850 RPM) | Đèn LED: ARGB Sync 5V 3-pin | Khả năng tản nhiệt (TDP): 260W | Socket tương thích: Intel LGA1700/1200/115x và AMD AM5/AM4',
 N'Tản nhiệt khí tháp đôi hiệu năng cao của DeepCool với khả năng làm mát êm ái cho các vi xử lý Core i7/i9 và Ryzen 7/9.',
 2, 1, 35, N'Đang kinh doanh'),

(N'NETW0104', N'Camera IP Wifi IMOU Ranger 2 4MP 2K Xoay 360 Độ (AI Phát Hiện Người, Đàm Thoại 2 Chiều)',
 12, N'IMOU', 990000, 690000, 60, 24, N'./anh pc/cam_imou.jpg',
 N'Độ phân giải: 4.0 Megapixel (2K QHD 2560x1440) | Góc quay quét: Ngang 355 độ, dọc -5 đến 80 độ | AI thông minh: Phát hiện người, bám theo chuyển động Smart Tracking, còi báo động | Đàm thoại: 2 chiều to rõ | Lưu trữ: Thẻ MicroSD up to 256GB hoặc Cloud',
 N'Camera giám sát gia đình thông minh góc nhìn toàn cảnh 360 độ không điểm mù, hồng ngoại ban đêm rõ nét.',
 1, 0, 75, N'Đang kinh doanh'),

(N'NETW0105', N'Hệ Thống Mesh Wi-Fi 6 TP-Link Deco X20 AX1800 (Bộ 2 Thiết Bị Băng Tần Kép Phủ Sóng 370m2)',
 12, N'TP-Link', 2890000, 2290000, 25, 24, N'./anh pc/mesh_tplink.jpg',
 N'Tốc độ: 1201 Mbps (5GHz) + 574 Mbps (2.4GHz) | Công nghệ: Wi-Fi 6, OFDMA, MU-MIMO, Seamless Roaming | Kết nối: Lên tới 150 thiết bị đồng thời | Cổng mạng: Mỗi thiết bị có 2 cổng Gigabit LAN/WAN tự nhận | Quản lý: Ứng dụng TP-Link Deco',
 N'Giải pháp phủ sóng mạng toàn bộ ngôi nhà hoặc văn phòng nhiều tầng không góc chết, chuyển vùng mượt mà một tên Wi-Fi duy nhất.',
 1, 0, 28, N'Đang kinh doanh'),

(N'NETW0106', N'Router Wi-Fi 6 Gaming ASUS RT-AX82U V2 Chuẩn AX5400 (RGB Aura Sync, Mobile Game Mode, AiProtection Pro)',
 12, N'ASUS', 4290000, 3690000, 20, 36, N'./anh pc/router_asus.jpg',
 N'Băng thông: AX5400 (4804 Mbps trên 5GHz + 574 Mbps trên 2.4GHz) | Đèn RGB: Asus Aura Sync tùy biến hàng triệu màu | Tính năng chơi game: Cổng chuyên dụng Gaming Port, Chế độ Mobile Game Mode giảm ping | Bảo mật: Trend Micro AiProtection Pro trọn đời',
 N'Bộ phát Wi-Fi gaming chuyên nghiệp tối ưu đường truyền cho game thủ, thiết kế đậm chất chiến binh và hệ thống đèn Aura RGB rực rỡ.',
 2, 0, 19, N'Đang kinh doanh'),

(N'PHON0105', N'Điện Thoại iPhone 16 Pro Max 256GB Chính Hãng VN/A (Titan Trắng | Chip A18 Pro | 6.9 inch Super Retina XDR)',
 13, N'Apple', 34990000, 32490000, 5, 24, N'./anh pc/phone_iphone16_pro.jpg',
 N'Màn hình: 6.9 inch Super Retina XDR OLED 120Hz | Chip: Apple A18 Pro 3nm | Bộ nhớ: 256GB | Camera: Fusion 48MP + Telephoto 5x + Nút Camera Control | Khung viền: Titanium cấp 5',
 N'iPhone 16 Pro Max bản Titan Trắng sang trọng, màn hình 6.9 inch siêu mỏng cùng chip A18 Pro hỗ trợ Apple Intelligence.',
 2, 0, 10, N'Đang kinh doanh'),

(N'PS5S0101', N'Máy Chơi Game Sony PlayStation 5 (PS5) Slim Standard Edition 1TB (Có Ổ Đĩa Blu-ray 4K Ultra HD)',
 13, N'Sony', 15490000, 13990000, 15, 12, N'./anh pc/console_ps5.jpg',
 N'Bộ vi xử lý: AMD Ryzen Zen 2 8 nhân 16 luồng up to 3.5GHz | Đồ họa: AMD Radeon RDNA 2 up to 2.23GHz (10.3 TFLOPS) | Bộ nhớ: 16GB GDDR6 256-bit | Ổ cứng: 1TB NVMe SSD tốc độ cao | Tay cầm: DualSense không dây Haptic Feedback',
 N'Thế hệ máy chơi game PlayStation 5 Slim thiết kế mỏng nhẹ hơn 30%, ổ cứng 1TB rộng rãi cùng khả năng xuất hình 4K 120Hz và Ray Tracing chân thực.',
 3, 1, 30, N'Đang kinh doanh'),

(N'CPUA7800', N'CPU AMD Ryzen 7 7800X3D (8 Nhân 16 Luồng | Up to 5.0GHz | 104MB Cache 3D V-Cache | Socket AM5)',
 6, N'AMD', 11990000, 10490000, 20, 36, N'./anh pc/cpu_amd.jpg',
 N'Số nhân / Số luồng: 8 Nhân 16 Luồng | Xung nhịp: Cơ bản 4.2GHz, Boost tối đa 5.0GHz | Bộ nhớ đệm L3: 96MB (Tổng Cache 104MB với công nghệ 3D V-Cache) | Chuẩn socket: AMD AM5 | TDP: 120W',
 N'Vi xử lý chơi game mạnh nhất hiện nay từ AMD được trang bị công nghệ 3D V-Cache độc quyền, tối ưu khung hình FPS mượt mà cho mọi tựa game Esports và AAA.',
 2, 1, 45, N'Đang kinh doanh'),

(N'KBAK0101', N'Bàn Phím Cơ Akko 3087 v2 Dragon Ball Super Goku (Akko Pink Switch v2, Keycap PBT Dye-Sub)',
 8, N'Akko', 1690000, 1390000, 25, 12, N'./anh pc/kb_akko.jpg',
 N'Layout: TKL 87 phím gọn gàng | Switch: Akko Pink Switch v2 (Linear, lực nhấn 45g) | Keycap: PBT Dye-subbed OEM profile họa tiết Goku bản quyền Toei | Kết nối: Cáp USB Type-C rời | Hỗ trợ: N-Key Rollover',
 N'Phiên bản đặc biệt Dragon Ball Son Goku với bộ keycap bền màu vĩnh viễn, cảm giác gõ êm mượt và hành trình phím nhạy bén.',
 2, 0, 52, N'Đang kinh doanh'),

(N'KBLG0102', N'Bàn Phím Cơ Không Dây Logitech G Pro X TKL Lightspeed RGB (GX Brown Switch, Kết Nối Đa Thiết Bị)',
 8, N'Logitech', 4790000, 3990000, 18, 24, N'./anh pc/kb_logitech.jpg',
 N'Công nghệ không dây: LIGHTSPEED độc quyền độ trễ 1ms + Bluetooth + Dây Type-C | Switch: GX Brown Tactile | Keycap: PBT Double-shot | Thời lượng pin: Lên đến 50 giờ chơi liên tục | Đèn LED: LIGHTSYNC RGB',
 N'Bàn phím cơ thi đấu thể thao điện tử chuẩn Pro được kiểm chứng bởi các tuyển thủ Esports thế giới, thiết kế bền bỉ kèm túi đựng du lịch cao cấp.',
 3, 1, 29, N'Đang kinh doanh'),

(N'MSLG0103', N'Chuột Gaming Logitech G502 HERO High Performance (Cảm Biến HERO 25.600 DPI, 11 Phím Lập Trình, Bộ Tạ Rời)',
 8, N'Logitech', 1390000, 990000, 50, 24, N'./anh pc/mouse_g502.jpg',
 N'Cảm biến: HERO 25K (DPI 100 - 25.600) | Tốc độ quét: > 400 IPS, gia tốc 40G | Phím bấm: 11 nút bấm có thể gán macro | Con lăn: Cuộn vô cực siêu nhanh Dual-mode | Phụ kiện: 5 tạ kim loại 3.6g',
 N'Mẫu chuột gaming bán chạy nhất hành tinh, công thái học vừa vặn lòng bàn tay, mắt đọc siêu chuẩn không gia tốc ảo.',
 2, 1, 110, N'Đang kinh doanh'),

(N'MSRZ0104', N'Chuột Gaming Siêu Nhẹ Razer DeathAdder V3 Pro Wireless (Cảm Biến Focus Pro 30K, Trọng Lượng Siêu Nhẹ 63g)',
 8, N'Razer', 3890000, 3190000, 20, 24, N'./anh pc/mouse_razer.jpg',
 N'Trọng lượng: Siêu nhẹ chỉ 63 gram | Cảm biến: Quang học Focus Pro 30K Optical Sensor | Switch: Razer Optical Mouse Gen-3 (Tuổi thọ 90 triệu lần nhấn) | Thời lượng pin: Lên tới 90 giờ',
 N'Tuyệt phẩm chuột gaming không dây siêu nhẹ cho game thủ bắn súng FPS chuyên nghiệp, form cầm DeathAdder huyền thoại được cải tiến tối đa.',
 2, 0, 34, N'Đang kinh doanh'),

(N'NBDE0934', N'Laptop Dell XPS 13 9340 (Intel Core Ultra 7 155H | 16GB LPDDR5X | 512GB PCIe Gen4 | 13.4 inch FHD+ IPS | Platinum)',
 2, N'Dell', 42990000, 38990000, 12, 24, N'./anh pc/lap_dell_xps.jpg',
 N'CPU: Intel Core Ultra 7 155H (16 nhân 22 luồng, tích hợp NPU Intel AI Boost) | RAM: 16GB LPDDR5X 7467MHz | Ổ cứng: 512GB M.2 PCIe NVMe SSD | Màn hình: 13.4 inch FHD+ 120Hz 500 nits 100% sRGB | Trọng lượng: 1.19 kg | Vỏ nhôm CNC Platinum',
 N'Đỉnh cao của dòng Ultrabook doanh nhân cao cấp với bàn phím liền mạch không viền Zero-lattice, touchpad vô hình và chip AI xử lý thông minh.',
 3, 1, 16, N'Đang kinh doanh'),

(N'NBHP0207', N'Laptop Gaming HP Victus 16-r0217TX (Intel Core i5-13500H | RTX 4050 6GB | 16GB DDR5 | 512GB SSD | 16.1 inch FHD 144Hz)',
 1, N'HP', 24990000, 21490000, 25, 12, N'./anh pc/lap_hp.jpg',
 N'CPU: Intel Core i5-13500H (12 nhân 16 luồng, Turbo 4.7GHz) | VGA: NVIDIA GeForce RTX 4050 6GB GDDR6 | RAM: 16GB DDR5 5200MHz | Ổ cứng: 512GB PCIe Gen4 NVMe SSD | Màn hình: 16.1 inch FHD IPS 144Hz | Âm thanh: B&O',
 N'HP Victus 16 thiết kế tối giản sang trọng, hiệu năng gaming mạnh mẽ với card RTX 4050 6GB và màn hình 16.1 inch 144Hz.',
 2, 0, 48, N'Đang kinh doanh'),

(N'NBLN015I', N'Laptop Gaming Lenovo Legion 5 16ARP9 (AMD Ryzen 7 7840HS | RTX 4060 8GB | 16GB DDR5 | 512GB SSD | 16 inch WQXGA 165Hz)',
 1, N'Lenovo', 32990000, 28990000, 30, 24, N'./anh pc/lap_lenovo.jpg',
 N'CPU: AMD Ryzen 7 7840HS (8 nhân 16 luồng, tới 5.1GHz) | VGA: NVIDIA GeForce RTX 4060 8GB GDDR6 | RAM: 16GB DDR5 5600MHz | Ổ cứng: 512GB PCIe 4.0 NVMe SSD | Màn hình: 16 inch WQXGA (2560x1600) 165Hz 100% sRGB | Bàn phím: RGB 4 vùng',
 N'Lenovo Legion 5 trang bị vi xử lý AMD Ryzen 7 mạnh mẽ, tản nhiệt ColdFront mát mẻ và bàn phím Legion TrueStrike RGB.',
 1, 0, 55, N'Đang kinh doanh'),

(N'NBTP0145', N'Laptop Lenovo ThinkPad E14 Gen 5 (Intel Core i7-1355U | 16GB DDR4 | 512GB NVMe SSD | 14 inch WUXGA IPS)',
 2, N'Lenovo', 23490000, 20990000, 20, 36, N'./anh pc/lap_thinkpad.jpg',
 N'CPU: Intel Core i7-1355U (10 nhân 12 luồng) | RAM: 16GB DDR4 3200MHz | Ổ cứng: 512GB SSD M.2 PCIe 4.0 | Màn hình: 14 inch WUXGA (1920x1200) 16:10 sắc nét 300 nits | Bàn phím: ThinkPad TrackPoint chống tràn nước',
 N'Dòng máy ThinkPad biểu tượng về độ bền bỉ và bàn phím gõ sướng nhất thế giới, bảo hành chính hãng 3 năm an tâm tuyệt đối.',
 2, 0, 31, N'Đang kinh doanh'),

(N'MBAS0760', N'Mainboard ASUS ROG STRIX B760-A GAMING WIFI D4 (Socket LGA1700 | ATX | PCIe 5.0 | Wi-Fi 6E)',
 6, N'ASUS', 6290000, 5490000, 18, 36, N'./anh pc/main_asus.jpg',
 N'Chipset: Intel B760 | Socket: LGA1700 (Hỗ trợ Gen 12, 13, 14) | Pha nguồn: 12+1 Power Stages 60A | Khe RAM: 4 khe DDR4 up to 5333MHz | Khe mở rộng: 1x PCIe 5.0 x16 bọc kim loại SafeSlot | M.2: 3 khe PCIe 4.0 tản nhiệt nhôm',
 N'Bo mạch chủ phân khúc cao cấp phối màu trắng bạc thời thượng, linh kiện chuẩn ROG mang lại khả năng cấp điện ổn định và thẩm mỹ tuyệt đỉnh.',
 2, 0, 22, N'Đang kinh doanh'),

(N'MBMS0760', N'Mainboard MSI B760M BOMBER DDR4 (Socket LGA1700 | M-ATX | Core Boost | Khe PCIe Steel Armor)',
 6, N'MSI', 2590000, 2190000, 35, 36, N'./anh pc/main_b760.jpg',
 N'Chipset: Intel B760 | Kích thước: Micro-ATX nhỏ gọn | Khe RAM: 2 khe DDR4 Dual Channel up to 4800+ MHz (OC) | Lưu trữ: 2 khe M.2 PCIe 4.0 x4 tốc độ cao | Cổng mạng: Realtek 2.5Gbps LAN',
 N'Mainboard quốc dân cho các dàn máy Gaming và đồ họa giá rẻ, chạy mượt các vi xử lý Core i5-12400F và i5-13400F.',
 1, 0, 68, N'Đang kinh doanh'),

(N'MOAS0278', N'Màn Hình Đồ Họa ASUS ProArt Display PA278CV (27 inch | 2K QHD 2560x1440 | IPS | 100% sRGB | Type-C 65W)',
 7, N'ASUS', 9490000, 8290000, 15, 36, N'./anh pc/mon_asus.jpg',
 N'Kích thước: 27 inch | Độ phân giải: 2K WQHD (2560x1440) | Tấm nền: IPS 178 độ | Màu sắc: 100% sRGB, 100% Rec. 709, Delta E < 2 | Chứng nhận: Calman Verified cân màu sẵn | Cổng kết nối: USB-C sạc 65W, HDMI, DisplayPort Daisy-chain',
 N'Màn hình chuẩn đồ họa chuyên nghiệp cho designer, editor dựng phim với độ chuẩn màu tuyệt đối và kết nối 1 cáp Type-C tiện lợi.',
 2, 1, 27, N'Đang kinh doanh'),

(N'MOLG027G', N'Màn Hình Gaming LG UltraGear 27GR75Q-B (27 inch | 2K QHD | 165Hz 1ms IPS | G-Sync Compatible | HDR10)',
 7, N'LG', 7690000, 6590000, 22, 24, N'./anh pc/mon_lg.jpg',
 N'Kích thước: 27 inch | Độ phân giải: 2K QHD (2560x1440) | Tần số quét: 165Hz | Thời gian phản hồi: 1ms (GtG) | Tấm nền: IPS 99% sRGB | Công nghệ: G-Sync Compatible, FreeSync Premium | Chân đế: Điều chỉnh độ cao, xoay dọc 90 độ',
 N'Dòng màn hình UltraGear thế hệ mới mang đến trải nghiệm đồ họa sắc nét gấp 1.7 lần Full HD và triệt tiêu hoàn toàn hiện tượng xé hình khi chơi game.',
 2, 1, 41, N'Đang kinh doanh'),

(N'PCGM0211', N'PC Gaming PCM Cyberpunk ARGB (Intel Core i5-13600K | RTX 4070 12GB | 32GB RAM DDR5 | 1TB NVMe | Case Kính)',
 3, N'PCM', 32900000, 28990000, 10, 36, N'./anh pc/pc11.jpg',
 N'CPU: Intel Core i5-13600K (14 nhân 20 luồng, up to 5.1GHz) | Tản nhiệt: Nước AIO 240 ARGB | Mainboard: B760 Gaming WiFi D5 | RAM: 32GB DDR5 5600MHz RGB | VGA: NVIDIA GeForce RTX 4070 12GB GDDR6X | Ổ cứng: 1TB NVMe Gen4 SSD | Nguồn: 750W 80 Plus',
 N'Cấu hình chiến mượt mọi tựa game AAA ở độ phân giải 2K max setting, ray tracing đỉnh cao và khả năng render video đồ họa vượt trội.',
 3, 1, 18, N'Đang kinh doanh'),

(N'PCWS0307', N'PC Đồ Họa PCM MASTER ARTIST (AMD Ryzen 9 7900X | RTX 4070 Ti 12GB | 32GB DDR5 | 1TB Gen4 SSD | Case Lian Li)',
 4, N'PCM', 48900000, 43900000, 8, 36, N'./anh pc/pc7.jpg',
 N'CPU: AMD Ryzen 9 7900X (12 nhân 24 luồng, Turbo 5.6GHz) | Tản nhiệt: AIO 360mm ARGB | Mainboard: X670 Gaming WiFi | RAM: 32GB DDR5 6000MHz | VGA: RTX 4070 Ti 12GB GDDR6X | SSD: 1TB Samsung Gen4 tốc độ 7000MB/s | Nguồn: 850W 80 Plus Gold | Case: Lian Li O11 Dynamic EVO',
 N'Trạm đồ họa cao cấp chuyên dụng cho dựng hình 3D Maya, Blender, kiến trúc AutoCAD và dựng phim 4K After Effects tốc độ siêu tốc.',
 3, 0, 11, N'Đang kinh doanh'),

(N'PCGM0209', N'PC Gaming PCM ARGB Prism Edition (Intel Core i7-13700F | RTX 4060 Ti 8GB | 32GB RAM DDR4 | 1TB NVMe SSD)',
 3, N'PCM', 26900000, 23990000, 14, 36, N'./anh pc/pc9.png',
 N'CPU: Intel Core i7-13700F (16 nhân 24 luồng, up to 5.2GHz) | Tản nhiệt: Khí RGB 4 ống đồng | Mainboard: B760M Gaming | RAM: 32GB DDR4 3200MHz | VGA: NVIDIA GeForce RTX 4060 Ti 8GB GDDR6 | SSD: 1TB PCIe NVMe M.2 | Nguồn: 650W 80 Plus | Vỏ case: ARGB Prism',
 N'Dàn máy chiến game hiện đại với hệ thống quạt LED RGB đa sắc, cân mượt mọi game Esports và làm đồ họa Photoshop, Premiere.',
 2, 1, 26, N'Đang kinh doanh'),

(N'PCGM0210', N'PC Gaming PCM Pink Cute Edition (Intel Core i5-12400F | RTX 3060 12GB | 16GB RAM | Vỏ Case Hồng Nữ Tính)',
 3, N'PCM', 19500000, 16990000, 15, 36, N'./anh pc/pc10.jpg',
 N'CPU: Intel Core i5-12400F (6 nhân 12 luồng, Turbo 4.4GHz) | RAM: 16GB (2x8GB) DDR4 3200MHz | VGA: RTX 3060 12GB GDDR6 White/Pink | SSD: 512GB NVMe M.2 | Nguồn: 600W 80 Plus | Vỏ case: Hồng pastel kính cường lực kèm 4 fan ARGB',
 N'Phiên bản PC tone màu hồng ngọt ngào dành riêng cho các nữ streamer và game thủ, hiệu năng mạnh mẽ cân tốt cả game lẫn công việc.',
 2, 0, 33, N'Đang kinh doanh'),

(N'PRCA0290', N'Máy In Laser Trắng Đen Đơn Năng Canon LBP2900 (Độ Phân Giải 2400x600 dpi | Khay Giấy 150 Tờ | Siêu Bền)',
 7, N'Canon', 4490000, 3990000, 40, 12, N'./anh pc/printer_canon.jpg',
 N'Loại máy in: Laser đen trắng đơn năng | Khổ giấy: A4, Letter | Tốc độ in: 12 trang/phút | Độ phân giải: 2400 x 600 dpi | Hộp mực: Canon 303 ~2000 trang | Cổng kết nối: USB 2.0',
 N'Mẫu máy in quốc dân huyền thoại của Canon nổi tiếng về độ bền nồi đồng cối đá, mực in rẻ và dễ thay thế, chi phí sử dụng cực thấp.',
 1, 0, 88, N'Đang kinh doanh'),

(N'PRHP0141', N'Máy In Laser Đa Năng HP LaserJet MFP M141w (In, Scan, Copy | Kết Nối Không Dây Wi-Fi | In Từ Điện Thoại)',
 7, N'HP', 3990000, 3390000, 30, 12, N'./anh pc/printer_hp.jpg',
 N'Chức năng: In, Sao chép (Copy), Quét (Scan) đa năng | Tốc độ in: 20 trang/phút | Công nghệ in: HP Auto-On/Auto-Off | Kết nối: Wi-Fi 802.11b/g/n, USB 2.0 | In di động: HP Smart App, Apple AirPrint | Khay: 150 tờ',
 N'Thiết kế nhỏ gọn bậc nhất trong dòng máy in đa năng, dễ dàng in ấn tài liệu trực tiếp từ điện thoại thông minh qua mạng Wi-Fi.',
 1, 0, 52, N'Đang kinh doanh'),

(N'PSCR0750', N'Nguồn Máy Tính Corsair RM750e 750W (80 Plus Gold | Chuẩn ATX 3.0 & PCIe 5.0 | Dây Rời Full Modular)',
 6, N'Corsair', 3190000, 2690000, 35, 84, N'./anh pc/psu_corsair.jpg',
 N'Công suất thực: 750W liên tục | Hiệu suất: 80 PLUS Gold | Chuẩn tương thích: ATX 3.0 và PCIe 5.0 (kèm cáp 12VHPWR cho RTX 40 series) | Quạt: 120mm Zero RPM im lặng | Dây cáp: Full Modular tháo rời 100%',
 N'Nguồn cao cấp chuẩn ATX 3.0 thế hệ mới của Corsair, tụ điện Nhật Bản chịu nhiệt 105°C và chính sách bảo hành chính hãng lên đến 7 năm.',
 2, 1, 40, N'Đang kinh doanh'),

(N'RAMC032G', N'RAM Corsair Vengeance RGB 32GB (2x16GB) DDR5 6000MHz White (C16 | Intel XMP 3.0 & AMD EXPO)',
 6, N'Corsair', 3590000, 2990000, 45, 36, N'./anh pc/ram_corsair.jpg',
 N'Dung lượng: 32GB Kit (2 thanh 16GB) | Chuẩn: DDR5 Bus 6000MHz | Timing: CL36-44-44-96 | Đèn LED: 10 vùng LED RGB động tùy biến iCUE | Tản nhiệt: Nhôm nguyên khối màu trắng tuyết',
 N'Bộ kit RAM DDR5 cao cấp tông màu trắng sang chảnh, xung nhịp 6000MHz cực cao mở ra băng thông dữ liệu tối đa cho gaming và sáng tạo nội dung.',
 2, 1, 58, N'Đang kinh doanh'),

(N'SSDS0990', N'Ổ Cứng SSD Samsung 990 Pro 1TB M.2 PCIe Gen 4.0 x4 NVMe (Tốc Độ Đọc 7450 MB/s, Ghi 6900 MB/s)',
 6, N'Samsung', 3290000, 2790000, 60, 60, N'./anh pc/ssd_samsung.jpg',
 N'Chuẩn giao tiếp: PCIe Gen 4.0 x4, NVMe 2.0 | Form Factor: M.2 2280 | Dung lượng: 1TB | Đọc tuần tự: Lên tới 7,450 MB/s | Ghi tuần tự: Lên tới 6,900 MB/s | Độ bền: 600 TBW | Bộ điều khiển: Samsung Pascal',
 N'Ổ cứng SSD NVMe nhanh nhất thế giới chuẩn PCIe 4.0 của Samsung, tối ưu hóa cho game thủ hạng nặng, dựng phim 4K/8K và thiết bị PS5.',
 2, 1, 94, N'Đang kinh doanh'),

(N'WATP0094', N'Đồng Hồ Thông Minh Apple Watch Series 9 GPS 45mm (Viền Nhôm Dây Cao Su Sport Band | Chống Nước 50m)',
 14, N'Apple', 11290000, 9890000, 20, 12, N'./anh pc/watch_apple.jpg',
 N'Kích thước mặt: 45mm | Màn hình: LTPO OLED Always-On 2000 nits | Chip: Apple S9 SiP lõi kép | Tính năng: Chạm hai lần (Double Tap) | Cảm biến: Điện tâm đồ ECG, SpO2, theo dõi giấc ngủ, đo nhiệt độ cơ thể',
 N'Thế hệ Apple Watch thông minh nhất với chip S9 siêu nhạy, màn hình siêu sáng ngoài trời nắng và trợ thủ theo dõi sức khỏe toàn diện mỗi ngày.',
 3, 1, 37, N'Đang kinh doanh'),

(N'WATR0265', N'Đồng Hồ Thể Thao Thông Minh Garmin Forerunner 265 (Màn Hình AMOLED Cảm Ứng | GPS Đa Băng Tần | Pin 13 Ngày)',
 14, N'Garmin', 12190000, 10990000, 18, 12, N'./anh pc/watch_garmin.jpg',
 N'Màn hình: AMOLED 1.3 inch cảm ứng kính Gorilla Glass 3 | Định vị: Đa băng tần GNSS với công nghệ SatIQ | Pin: Lên đến 13 ngày | Tính năng: Báo cáo buổi sáng Morning Report, Trạng thái luyện tập Training Readiness, VO2 Max',
 N'Người bạn đồng hành số 1 cho người chạy bộ và ba môn phối hợp (Triathlon), tích hợp kho nhạc và kế hoạch tập luyện cá nhân hóa theo từng ngày.',
 2, 0, 24, N'Đang kinh doanh'),

(N'NBAS507Z', N'Laptop Gaming ASUS TUF Gaming F15 FX507ZC4 (Intel Core i5-12500H | RTX 3050 | 16GB | 512GB | 15.6 inch 144Hz)',
 1, N'ASUS', 22490000, 18990000, 14, 24, N'./anh pc/lap_asus_tuf_f15.jpg',
 N'CPU: Intel Core i5-12500H (12 nhân 16 luồng) | VGA: RTX 3050 4GB GDDR6 | RAM: 16GB DDR4 3200MHz | SSD: 512GB NVMe | Màn hình: 15.6 inch FHD 144Hz Adaptive-Sync',
 N'ASUS TUF Gaming F15 chuẩn độ bền quân đội Mỹ MIL-STD-810H, tản nhiệt Arc Flow 84 cánh êm ái.',
 2, 1, 27, N'Đang kinh doanh'),

(N'NBAC1551', N'Laptop Gaming Acer Nitro V 15 ANV15-51 (Intel Core i5-13420H | RTX 4050 6GB | 16GB DDR5 | 512GB | 15.6 inch 144Hz)',
 1, N'Acer', 23990000, 20490000, 11, 24, N'./anh pc/lap_acer_nitro_v.jpg',
 N'CPU: Intel Core i5-13420H | VGA: NVIDIA GeForce RTX 4050 6GB GDDR6 | RAM: 16GB DDR5 5200MHz | SSD: 512GB Gen4 | Màn hình: 15.6 inch FHD IPS 144Hz',
 N'Acer Nitro V 15 mang thiết kế tối giản hiện đại, kết hợp sức mạnh RTX 4050 và hệ thống 2 quạt tản nhiệt tối ưu.',
 2, 1, 21, N'Đang kinh doanh'),

(N'NBAP13M3', N'Laptop Apple MacBook Air 13 inch M3 2024 16GB/256GB (Midnight | Liquid Retina | Pin 18 Giờ)',
 2, N'Apple', 28990000, 26490000, 12, 12, N'./anh pc/lap_macbook_air_m3.jpg',
 N'Chip: Apple M3 8-core CPU / 8-core GPU | RAM: 16GB Unified Memory | SSD: 256GB | Màn hình: 13.6 inch Liquid Retina True Tone | Trọng lượng: 1.24 kg | Màu: Midnight',
 N'MacBook Air M3 màu Midnight siêu mỏng nhẹ không quạt tản nhiệt, hiệu năng vượt trội cho văn phòng, lập trình và sáng tạo nội dung.',
 3, 1, 33, N'Đang kinh doanh'),

(N'NBAS1505', N'Laptop ASUS Vivobook 15 OLED A1505VA (Intel Core i5-13500H | 16GB | 512GB SSD | 15.6 inch FHD OLED)',
 2, N'ASUS', 18990000, 16490000, 16, 24, N'./anh pc/lap_asus_vivobook_15.jpg',
 N'CPU: Intel Core i5-13500H | RAM: 16GB DDR4 | SSD: 512GB NVMe | Màn hình: 15.6 inch FHD OLED 600 nits, 100% DCI-P3, Pantone Validated | Bảo mật: Vân tay 1 chạm',
 N'ASUS Vivobook 15 OLED sở hữu màn hình Lumina OLED chuẩn điện ảnh 100% DCI-P3 bảo vệ mắt cùng chip H hiệu năng cao.',
 2, 0, 29, N'Đang kinh doanh'),

(N'PCGM0301', N'PC Gaming PCM SHADOW RTX 4060 (Intel Core i5-13400F | RTX 4060 8GB | 16GB | 512GB NVMe | Tản Nước AIO 240)',
 3, N'PCM Build', 24990000, 21990000, 8, 36, N'./anh pc/pc_gaming_black.jpg',
 N'CPU: Intel Core i5-13400F | Mainboard: B760M Gaming | RAM: 16GB DDR4 3200MHz RGB | VGA: RTX 4060 8GB GDDR6 | SSD: 512GB NVMe | Tản nhiệt: AIO 240mm ARGB | Case: Kính cường lực Đen',
 N'Cấu hình PC Gaming PCM SHADOW tông đen huyền bí kết hợp tản nhiệt nước AIO ARGB, cân mượt mọi tựa game AAA ở Full HD / 2K.',
 3, 1, 14, N'Đang kinh doanh'),

(N'PCGM0302', N'PC Gaming PCM CRIMSON RYZEN 7 (AMD Ryzen 7 5700X | RTX 4060 Ti 8GB | 32GB | 1TB NVMe | LED Red ARGB)',
 3, N'PCM Build', 26990000, 23990000, 6, 36, N'./anh pc/pc_gaming_red.jpg',
 N'CPU: AMD Ryzen 7 5700X (8 nhân 16 luồng) | Mainboard: B550M | RAM: 32GB DDR4 3200MHz | VGA: RTX 4060 Ti 8GB | SSD: 1TB NVMe | Case: Mid-Tower Kính Cường Lực Fan Đỏ',
 N'Bộ PC Gaming PCM CRIMSON phong cách Đen - Đỏ mạnh mẽ, sẵn 32GB RAM cho cả stream game và edit video.',
 3, 0, 11, N'Đang kinh doanh'),

(N'PCWS0401', N'PC Đồ Họa PCM AI WORKSTATION PRO (Intel Core i9-14900K | RTX 4090 24GB | 64GB DDR5 | 2TB Gen4 SSD)',
 4, N'PCM Build', 89990000, 84990000, 3, 36, N'./anh pc/pc_workstation_pro.jpg',
 N'CPU: Intel Core i9-14900K | Mainboard: Z790 Creator Pro | RAM: 64GB DDR5 6000MHz | VGA: RTX 4090 24GB GDDR6X | SSD: 2TB PCIe 4.0 NVMe | PSU: 1000W 80 Plus Platinum | Case: Workstation Tối Giản',
 N'Cỗ máy trạm AI Workstation chuyên dụng train LLM, render 3D Octane/Redshift và dựng phim 8K chuyên nghiệp.',
 4, 0, 5, N'Đang kinh doanh'),

(N'PCWS0402', N'PC Đồ Họa PCM CREATOR PRO 100M (Intel Core i7-14700K | RTX 4080 Super 16GB | 64GB DDR5 | 2TB SSD)',
 4, N'PCM Build', 69990000, 64990000, 4, 36, N'./anh pc/pc_creator_white.jpg',
 N'CPU: Intel Core i7-14700K | VGA: RTX 4080 SUPER 16GB | RAM: 64GB DDR5 | SSD: 2TB NVMe Gen4 | Tản nhiệt: AIO 360mm | PSU: 850W 80 Plus Gold',
 N'Hệ thống PC Đồ họa cao cấp tối ưu hiệu năng đa nhiệm cho Studio thiết kế, kiến trúc và sản xuất nội dung số.',
 3, 0, 7, N'Đang kinh doanh'),

(N'PCOF7010', N'PC Văn Phòng Đồng Bộ Dell OptiPlex 7010 SFF (Intel Core i5-13500 | 16GB RAM | 512GB NVMe SSD)',
 5, N'Dell', 15490000, 13990000, 20, 36, N'./anh pc/pc_office_dell.jpg',
 N'CPU: Intel Core i5-13500 (14 nhân 20 luồng) | RAM: 16GB DDR4 3200MHz | SSD: 512GB M.2 PCIe NVMe | Đồ họa: Intel UHD 770 | Kiểu dáng: Small Form Factor nhỏ gọn',
 N'Máy tính đồng bộ doanh nghiệp Dell OptiPlex 7010 SFF siêu bền, vận hành êm ái 24/7 và tiết kiệm diện tích bàn làm việc.',
 2, 0, 34, N'Đang kinh doanh'),

(N'PCOF280G', N'PC Văn Phòng Đồng Bộ HP Pro Tower 280 G9 (Intel Core i3-13100 | 8GB RAM | 256GB NVMe SSD | Win 11)',
 5, N'HP', 11290000, 9890000, 25, 24, N'./anh pc/pc_office_hp.jpg',
 N'CPU: Intel Core i3-13100 (4 nhân 8 luồng) | RAM: 8GB DDR4 3200MHz | SSD: 256GB PCIe NVMe | Kết nối: Wi-Fi 6, Bluetooth 5.2, HDMI, VGA | HĐH: Windows 11 Home SL',
 N'HP Pro Tower 280 G9 giải pháp máy tính văn phòng ổn định, bảo mật cao và dễ dàng nâng cấp cho doanh nghiệp vừa và nhỏ.',
 1, 0, 28, N'Đang kinh doanh'),

(N'SSDWD850', N'Ổ Cứng SSD WD Black SN850X 1TB M.2 NVMe PCIe Gen4 x4 (Đọc 7300 MB/s | Ghi 6300 MB/s)',
 6, N'Western Digital', 3190000, 2590000, 45, 60, N'./anh pc/ssd_wd_sn850x.jpg',
 N'Dung lượng: 1TB | Chuẩn: M.2 2280 PCIe Gen4 x4 NVMe | Đọc tuần tự: 7,300 MB/s | Ghi tuần tự: 6,300 MB/s | Độ bền: 600 TBW | Tính năng: Game Mode 2.0',
 N'SSD hiệu năng cao WD Black SN850X tối ưu cho game thủ PC, laptop cao cấp và mở rộng bộ nhớ PS5.',
 2, 1, 52, N'Đang kinh doanh'),

(N'RAMGS032', N'RAM Desktop G.SKILL Trident Z5 RGB 32GB (2x16GB) DDR5 6000MHz (Silver | Intel XMP 3.0)',
 6, N'G.SKILL', 3890000, 3390000, 30, 36, N'./anh pc/ram_gskill_trident.jpg',
 N'Dung lượng: 32GB (2x16GB) | Chuẩn: DDR5 | Bus: 6000MHz | Độ trễ: CL36 | Tản nhiệt: Nhôm phay xước Silver kèm thanh LED RGB | Hỗ trợ: Intel XMP 3.0',
 N'Dòng RAM DDR5 flagship G.SKILL Trident Z5 RGB thiết kế sang trọng, xung nhịp cao cho các dàn PC Gaming và Workstation.',
 1, 0, 41, N'Đang kinh doanh'),

(N'MODE2724', N'Màn Hình Đồ Họa Dell UltraSharp U2724D (27 inch | 2K QHD | IPS Black | 120Hz | 98% DCI-P3)',
 7, N'Dell', 12490000, 10990000, 12, 36, N'./anh pc/mon_dell_u2724d.jpg',
 N'Kích thước: 27 inch | Độ phân giải: QHD (2560x1440) | Tấm nền: IPS Black tương phản 2000:1 | Tần số quét: 120Hz | Màu sắc: 100% sRGB, 98% DCI-P3 | Chứng nhận: TÜV Eye Comfort 5 sao',
 N'Màn hình đồ họa Dell UltraSharp U2724D thế hệ mới nâng cấp tần số quét 120Hz và tấm nền IPS Black cho độ sâu màu ấn tượng.',
 3, 0, 19, N'Đang kinh doanh'),

(N'MOAO24G4', N'Màn Hình Gaming AOC 24G4 (24 inch | Full HD | Fast IPS | 180Hz | 0.5ms | Adaptive Sync)',
 7, N'AOC', 3990000, 3290000, 22, 36, N'./anh pc/mon_aoc_24g4.jpg',
 N'Kích thước: 23.8 inch | Độ phân giải: Full HD (1920x1080) | Tấm nền: Fast IPS | Tần số quét: 180Hz | Phản hồi: 0.5ms MPRT / 1ms GtG | Chân đế: Công thái học xoay 90 độ',
 N'Màn hình gaming quốc dân AOC 24G4 tần số quét 180Hz và tốc độ phản hồi 0.5ms siêu mượt cho game FPS.',
 2, 1, 64, N'Đang kinh doanh'),

(N'KBKC0201', N'Bàn Phím Cơ Không Dây Keychron K2 Pro QMK/VIA RGB (Layout 75% | Hot-Swap | Keycap PBT)',
 8, N'Keychron', 2590000, 2190000, 18, 12, N'./anh pc/kb_keychron_k2.jpg',
 N'Layout: 75% (84 phím) | Kết nối: Bluetooth 5.1 (3 thiết bị) & USB-C | Switch: Keychron K Pro Hot-swappable | Keycap: Double-shot PBT OSA | Hỗ trợ: QMK/VIA, Windows & macOS',
 N'Bàn phím cơ Keychron K2 Pro hỗ trợ lập trình phím QMK/VIA và lót foam tiêu âm sẵn, gõ êm mượt trên cả Windows lẫn Mac.',
 2, 0, 38, N'Đang kinh doanh'),

(N'MSLG0202', N'Chuột Gaming Không Dây Logitech G Pro X Superlight 2 (60g | Cảm Biến HERO 2 32.000 DPI | USB-C)',
 8, N'Logitech', 3790000, 3390000, 15, 24, N'./anh pc/mouse_logitech_superlight2.jpg',
 N'Trọng lượng: 60g siêu nhẹ | Cảm biến: HERO 2 (tới 32.000 DPI) | Switch: Lightforce Hybrid Optical-Mechanical | Kết nối: Lightspeed Wireless | Pin: Lên tới 95 giờ (Sạc USB-C)',
 N'Chuột gaming Esports hàng đầu thế giới Logitech G Pro X Superlight 2 được các tuyển thủ chuyên nghiệp tin dùng.',
 2, 1, 47, N'Đang kinh doanh'),

(N'ACUG100W', N'Củ Sạc Nhanh UGREEN Nexode 100W GaN 4 Cổng (3x USB-C, 1x USB-A | Sạc Laptop, MacBook, Điện Thoại)',
 9, N'UGREEN', 1290000, 890000, 40, 18, N'./anh pc/acc_ugreen_gan100w.jpg',
 N'Công suất tối đa: 100W | Công nghệ: GaN II mát mẻ nhỏ gọn | Cổng sạc: 3x USB-C PD 3.0 + 1x USB-A QC 3.0 | Tương thích: MacBook Pro/Air, Laptop Type-C, iPhone, iPad',
 N'Củ sạc UGREEN Nexode 100W GaN sạc cùng lúc 4 thiết bị, thay thế hoàn toàn cục sạc laptop cồng kềnh.',
 1, 1, 73, N'Đang kinh doanh'),

(N'ACBL1560', N'Balo Gaming ASUS ROG Ranger BP2800 35L (Chống Nước | Đựng Laptop 18 Inch | Thiết Kế Chuẩn Gaming)',
 9, N'ASUS', 2490000, 1990000, 16, 12, N'./anh pc/acc_balo_asus_rog.jpg',
 N'Dung tích: 35 Lít | Tương thích: Laptop Gaming lên tới 18 inch | Chất liệu: Polyester 1260D chống thấm nước | Ngăn chứa: Ngăn chống sốc dày dặn, nhiều ngăn phụ kiện',
 N'Balo ASUS ROG Ranger BP2800 không gian rộng rãi 35L bảo vệ an toàn laptop gaming và đầy đủ gear khi di chuyển.',
 1, 0, 22, N'Đang kinh doanh'),

(N'AUDL0201', N'Tai Nghe Gaming Logitech G Pro X 7.1 Surround (Micro Blue VO!CE | Đệm Tai Memory Foam)',
 10, N'Logitech', 2990000, 2490000, 20, 24, N'./anh pc/headset_logitech_gpro.jpg',
 N'Driver: PRO-G 50mm | Âm thanh: DTS Headphone:X 2.0 7.1 Surround | Micro: Công nghệ lọc âm Blue VO!CE tháo rời | Khung: Nhôm & Thép | Kết nối: USB Sound Card & Jack 3.5mm',
 N'Tai nghe Logitech G Pro X mang lại âm thanh định vị bước chân chuẩn xác và giọng nói trong trẻo chuẩn phòng thu.',
 2, 0, 35, N'Đang kinh doanh'),

(N'AUDL0202', N'Loa Vi Tính Bluetooth Logitech Z407 2.1 (Công Suất 80W | Loa Siêu Trầm | Núm Xoay Điều Khiển Không Dây)',
 10, N'Logitech', 2490000, 1990000, 14, 24, N'./anh pc/speaker_logitech_z407.jpg',
 N'Hệ thống: 2.1 (2 loa vệ tinh + 1 Subwoofer) | Công suất đỉnh: 80W (40W RMS) | Kết nối: Bluetooth 5.0, USB, Jack 3.5mm | Điều khiển: Núm xoay không dây tiện lợi',
 N'Loa Logitech Z407 âm trầm sâu lắng mạnh mẽ, loa vệ tinh đặt đứng hoặc nằm ngang linh hoạt trên bàn làm việc.',
 1, 0, 26, N'Đang kinh doanh'),

(N'COOL0201', N'Tản Nhiệt Nước AIO DeepCool LS720 SE 360mm ARGB (Bơm Thế Hệ 4 | Gương Vô Cực | 3 Fan 120mm)',
 11, N'DeepCool', 2790000, 2390000, 15, 36, N'./anh pc/aio_deepcool_ls720.jpg',
 N'Kích thước Radiator: 360mm (3x 120mm Fan ARGB) | Tốc độ bơm: 3100 RPM | Công nghệ: Chống rò rỉ Anti-Leak | Socket hỗ trợ: Intel LGA1700/1200 & AMD AM5/AM4',
 N'Tản nhiệt nước AIO 360mm DeepCool LS720 SE mặt gương vô cực tuyệt đẹp, cân tốt các CPU i7/i9 và Ryzen 9.',
 2, 0, 24, N'Đang kinh doanh'),

(N'COOL0202', N'Tản Nhiệt Khí Cao Cấp Noctua NH-D15 Chromax.Black (Tháp Đôi | 2 Quạt 140mm PWM | Siêu Êm)',
 11, N'Noctua', 3190000, 2890000, 10, 72, N'./anh pc/cooler_noctua_nhd15.jpg',
 N'Thiết kế: Dual Tower 6 ống đồng | Quạt đi kèm: 2x Noctua NF-A15 HS-PWM Chromax.Black 140mm | Độ ồn tối đa: 24.6 dB(A) | Bảo hành: 6 năm',
 N'Huyền thoại tản nhiệt khí Noctua NH-D15 phiên bản đen toàn tập Chromax.Black, hiệu năng ngang ngửa tản nước AIO và siêu bền bỉ.',
 1, 0, 17, N'Đang kinh doanh'),

(N'NETW0201', N'Router Wi-Fi 6 TP-Link Archer AX55 Chuẩn AX3000 (4 Ăng-ten | Hỗ Trợ EasyMesh & USB 3.0)',
 12, N'TP-Link', 1890000, 1490000, 28, 24, N'./anh pc/router_tplink_ax55.jpg',
 N'Chuẩn Wi-Fi: Wi-Fi 6 AX3000 (2402 Mbps 5GHz + 574 Mbps 2.4GHz) | Công nghệ: OFDMA, MU-MIMO, Beamforming, EasyMesh | Cổng: 1 WAN + 4 LAN Gigabit + 1 USB 3.0',
 N'TP-Link Archer AX55 băng tần kép tốc độ cao, giảm độ trễ tối đa khi chơi game online và xem phim 4K.',
 1, 1, 49, N'Đang kinh doanh'),

(N'NETW0202', N'Camera IP Wifi EZVIZ C6N 2K 4MP Xoay 360 Độ (Theo Dõi Chuyển Động | Đàm Thoại 2 Chiều)',
 12, N'EZVIZ', 790000, 549000, 45, 24, N'./anh pc/cam_ezviz_c6n.jpg',
 N'Độ phân giải: 2K (2560x1440) 4MP | Góc quay: Ngang 340 độ, dọc 55 độ | Hồng ngoại ban đêm: Smart IR 10m | Tính năng: Smart Tracking, Đàm thoại 2 chiều, Chế độ ngủ riêng tư',
 N'Camera an ninh trong nhà EZVIZ C6N 2K sắc nét, cài đặt dễ dàng qua điện thoại và hỗ trợ lưu thẻ nhớ tới 256GB.',
 1, 1, 82, N'Đang kinh doanh'),

(N'CONS0201', N'Máy Chơi Game Nintendo Switch V2 Neon Blue/Red (Màn Hình 6.2 inch | Hỗ Trợ Xuất TV Full HD)',
 13, N'Nintendo', 7990000, 6890000, 12, 12, N'./anh pc/console_nintendo_oled.jpg',
 N'Màn hình: 6.2 inch cảm ứng HD | Bộ nhớ trong: 32GB (Hỗ trợ microSD) | Chế độ chơi: Cầm tay Handheld, Tabletop & TV Docked | Tay cầm: 2x Joy-Con Neon Blue/Red',
 N'Máy chơi game gia đình Nintendo Switch V2 với kho game độc quyền Mario, Zelda, Pokémon cực hấp dẫn.',
 2, 0, 31, N'Đang kinh doanh'),

(N'WATS0074', N'Đồng Hồ Thông Minh Samsung Galaxy Watch 7 44mm Bluetooth (Chip 3nm | Kính Sapphire | GPS Kép)',
 14, N'Samsung', 8490000, 7290000, 16, 12, N'./anh pc/watch_samsung_7.jpg',
 N'Kích thước: 44mm | Màn hình: Super AMOLED kính Sapphire | Chip: Exynos W1000 3nm | Cảm biến: BioActive (Nhịp tim, ECG, SpO2, BIA) | GPS: Băng tần kép | Chống nước: 5ATM + IP68',
 N'Samsung Galaxy Watch 7 44mm tích hợp Galaxy AI phân tích giấc ngủ và chỉ số năng lượng mỗi ngày.',
 2, 1, 29, N'Đang kinh doanh'),

(N'WATH0056', N'Đồng Hồ Thông Minh Huawei Watch GT 5 46mm (Dây Da Nâu | Viền Thép 316L | Pin 14 Ngày)',
 14, N'Huawei', 5990000, 5290000, 14, 12, N'./anh pc/watch_huawei_gt5.jpg',
 N'Kích thước: 46mm | Màn hình: AMOLED 1.43 inch | Chất liệu: Thép không gỉ 316L | Cảm biến: TruSense đo nhịp tim, SpO2, Stress | Pin: Lên tới 14 ngày | Tương thích: Android & iOS',
 N'Huawei Watch GT 5 46mm thiết kế bát giác nam tính lịch lãm với dây da sang trọng và thời lượng pin lên đến 2 tuần.',
 2, 0, 23, N'Đang kinh doanh');

-- ============================================================================
-- KHUYẾN MÃI & MÃ GIẢM GIÁ (UC13, UC16)
-- ============================================================================
INSERT INTO dbo.KHUYENMAI (
    TEN_KHUYEN_MAI, MA_GIAM_GIA, LOAI_GIAM_GIA, MUC_GIAM_GIA, GIA_TRI_DON_TOI_THIEU, MUC_GIAM_TOI_DA,
    GIOI_HAN_SU_DUNG, SO_LUOT_DA_DUNG, NGAY_BAT_DAU, NGAY_KET_THUC, MO_TA, DANG_HOAT_DONG
)
VALUES
(N'Giảm 500.000đ cho đơn từ 10 triệu', N'PCM500K', N'AMOUNT', 500000, 10000000, 500000,
 100, 12, '2025-01-01', '2027-12-31', N'Giảm trực tiếp 500.000đ cho các đơn hàng Laptop, PC từ 10.000.000đ', 1),
(N'Ưu đãi 5% tối đa 1.500.000đ', N'GIAM5', N'PERCENT', 5, 5000000, 1500000,
 200, 25, '2025-01-01', '2027-12-31', N'Giảm 5% (tối đa 1.500.000đ) cho đơn hàng từ 5.000.000đ', 1),
(N'Tân thủ giảm 200.000đ mọi đơn hàng', N'NEWUSER', N'AMOUNT', 200000, 1000000, 200000,
 500, 40, '2025-01-01', '2027-12-31', N'Chào mừng khách hàng mới giảm ngay 200.000đ cho đơn từ 1.000.000đ', 1),
(N'Khuyến mãi Hè đã hết hạn (Test ngoại lệ)', N'HETHAN', N'PERCENT', 10, 2000000, 1000000,
 50, 10, '2024-01-01', '2024-06-30', N'Mã đã hết hạn để kiểm thử luồng ngoại lệ UC16', 1);

-- ============================================================================
-- ĐƠN HÀNG MẪU (Để kiểm thử UC08, UC11 và Thống kê doanh thu UC14)
-- ============================================================================
INSERT INTO dbo.DONHANG (
    MA_DON_HANG, ID_TAIKHOAN, TEN_NGUOI_NHAN, DIEN_THOAI_NGUOI_NHAN, DIA_CHI_GIAO_HANG, GHI_CHU,
    PHUONG_THUC_THANH_TOAN, TAM_TINH, MA_GIAM_GIA, SO_TIEN_GIAM, TONG_TIEN, TRANG_THAI_DON_HANG, NGAY_TAO, NGAY_CAP_NHAT
)
VALUES
(N'DH20261101', 4, N'Lê Hoàng Khách Hàng', N'0987654321', N'Số 12 Cầu Giấy, Phường Quan Hoa, Cầu Giấy, Hà Nội', N'Giao giờ hành chính giúp mình',
 N'COD - Thanh toán khi nhận hàng', 31990000, N'PCM500K', 500000, 31490000, N'Đã giao', DATEADD(DAY, -5, GETDATE()), DATEADD(DAY, -3, GETDATE())),

(N'DH20261102', 5, N'Phạm Minh Anh', N'0905112233', N'45 Nguyễn Thị Minh Khai, Quận 1, TP.HCM', N'Gọi trước khi giao 30 phút',
 N'COD - Thanh toán khi nhận hàng', 25399000, N'PCM500K', 500000, 24899000, N'Đã giao', DATEADD(DAY, -2, GETDATE()), DATEADD(DAY, -1, GETDATE())),

(N'DH20261103', 4, N'Lê Hoàng Khách Hàng', N'0987654321', N'Số 12 Cầu Giấy, Phường Quan Hoa, Cầu Giấy, Hà Nội', N'Lắp sẵn driver card màn hình',
 N'COD - Thanh toán khi nhận hàng', 15688000, N'NEWUSER', 200000, 15488000, N'Đang giao', DATEADD(DAY, -1, GETDATE()), GETDATE()),

(N'DH20261104', 4, N'Lê Hoàng Khách Hàng', N'0987654321', N'Số 12 Cầu Giấy, Phường Quan Hoa, Cầu Giấy, Hà Nội', N'Đơn mới đặt chờ nhân viên xác nhận',
 N'COD - Thanh toán khi nhận hàng', 12990000, NULL, 0, 12990000, N'Chờ xác nhận', GETDATE(), GETDATE());

INSERT INTO dbo.CHITIETDONHANG (ID_DONHANG, ID_SANPHAM, MA_SAN_PHAM, TEN_SAN_PHAM, DUONG_DAN_ANH, DON_GIA, SO_LUONG, THANH_TIEN)
VALUES
(1, 1, N'NBGI0099', N'Laptop Gigabyte AORUS 16X 9KG-43VNC54SH (Intel Core i7-13650HX | RTX 4060 | 16 inch WQXGA | 16GB | 1TB | Win 11 | Xám)', N'./anh pc/lap1.jpg', 31990000, 1, 31990000),
(2, 8, N'PCAPT0199', N'PC ULTRA GAMING AI - PCAP TITAN (Intel Core i5-12400F | RTX 4060 8GB | 16GB RAM | 500GB NVMe SSD | PSU 650W)', N'./anh pc/pc8.jpg', 25399000, 1, 25399000),
(3, 16, N'VGGI0324', N'VGA Gigabyte GeForce RTX 3060 WINDFORCE OC 12GB (GDDR6 | 192-bit | Dual Fan)', N'./anh pc/vga.jpg', 7999000, 1, 7999000),
(3, 20, N'MOSS0148', N'Màn Hình Đồ Họa SAMSUNG ViewFinity S8 LS27B800 (27 inch | 4K UHD | IPS | 98% DCI-P3 | USB-C 90W)', N'./anh pc/monitor_ss.jpg', 7689000, 1, 7689000),
(4, 6, N'NBAC0403', N'Laptop Acer Aspire 5 A514-56P-55K5 NX.KHRSV.003 (Core i5-1335U | 16GB LPDDR5 | 512GB SSD | 14 inch WUXGA IPS | Win 11)', N'./anh pc/lap_acer.jpg', 12990000, 1, 12990000);

INSERT INTO dbo.LICHSUTRANGTHAIDONHANG (ID_DONHANG, TRANG_THAI, GHI_CHU, NGUOI_CAP_NHAT, NGAY_CAP_NHAT)
VALUES
(1, N'Chờ xác nhận', N'Khách hàng tạo đơn hàng trực tuyến', N'khachhang', DATEADD(DAY, -5, GETDATE())),
(1, N'Đang giao', N'Nhân viên đã xác nhận và bàn giao vận chuyển', N'staff', DATEADD(DAY, -4, GETDATE())),
(1, N'Đã giao', N'Giao hàng thành công và thu COD đủ', N'staff', DATEADD(DAY, -3, GETDATE())),
(2, N'Chờ xác nhận', N'Khách hàng tạo đơn hàng trực tuyến', N'minhanh', DATEADD(DAY, -2, GETDATE())),
(2, N'Đã giao', N'Khách nhận máy tại TP.HCM và thanh toán COD', N'staff', DATEADD(DAY, -1, GETDATE())),
(3, N'Chờ xác nhận', N'Khách hàng tạo đơn hàng trực tuyến', N'khachhang', DATEADD(DAY, -1, GETDATE())),
(3, N'Đang giao', N'Đã đóng gói VGA và Màn hình, đang giao', N'staff', GETDATE()),
(4, N'Chờ xác nhận', N'Khách hàng tạo đơn hàng trực tuyến', N'khachhang', GETDATE());

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
END;
GO

-- Sổ địa chỉ dùng tại Hồ sơ và Thanh toán, cho cả cài mới và nâng cấp.
IF OBJECT_ID(N'dbo.DIACHIGIAOHANG', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DIACHIGIAOHANG (
        ID_DIACHI INT IDENTITY(1,1) PRIMARY KEY,
        ID_TAIKHOAN INT NOT NULL REFERENCES dbo.TAIKHOAN(ID_TAIKHOAN) ON DELETE CASCADE,
        TEN_NGUOI_NHAN NVARCHAR(100) NOT NULL,
        SO_DIEN_THOAI NVARCHAR(20) NOT NULL,
        TINH_THANH NVARCHAR(100) NOT NULL,
        PHUONG_XA NVARCHAR(100) NOT NULL,
        DIA_CHI_CHI_TIET NVARCHAR(255) NOT NULL,
        LA_MAC_DINH BIT NOT NULL CONSTRAINT DF_DIACHIGIAOHANG_MAC_DINH DEFAULT (0)
    );
    CREATE INDEX IX_DIACHIGIAOHANG_TAIKHOAN ON dbo.DIACHIGIAOHANG (ID_TAIKHOAN, LA_MAC_DINH DESC, ID_DIACHI DESC);
    CREATE UNIQUE INDEX UX_DIACHIGIAOHANG_MAC_DINH ON dbo.DIACHIGIAOHANG (ID_TAIKHOAN) WHERE LA_MAC_DINH=1;
END;
GO

-- PHANTOM 2026-12-19. Chạy trên CSDL cửa hàng, không nạp lại dữ liệu mẫu.
SET XACT_ABORT ON;
BEGIN TRAN;
IF COL_LENGTH('dbo.DONHANG','DA_THU_QR') IS NULL
    ALTER TABLE dbo.DONHANG ADD DA_THU_QR datetime2 NULL, TIEN_HOAN decimal(18,0) NOT NULL DEFAULT 0;
IF COL_LENGTH('dbo.CHITIETDONHANG','THANG_BH') IS NULL
    ALTER TABLE dbo.CHITIETDONHANG ADD THANG_BH int NULL;
IF COL_LENGTH('dbo.LIENHE','GHI_CHU_NV') IS NULL
    ALTER TABLE dbo.LIENHE ADD GHI_CHU_NV nvarchar(1000) NULL, NHAN_VIEN nvarchar(50) NULL, CAP_NHAT datetime2 NULL;
IF OBJECT_ID('dbo.PC_QR') IS NULL
    CREATE TABLE dbo.PC_QR (Ma varchar(22) PRIMARY KEY, Don int UNIQUE NOT NULL REFERENCES dbo.DONHANG, Tien decimal(18,0) NOT NULL,
        BankCode varchar(30) NOT NULL, TaiKhoan varchar(50) NOT NULL, TaiKhoanAo varchar(50) NOT NULL, Tao datetime2 NOT NULL DEFAULT SYSDATETIME());
IF OBJECT_ID('dbo.PC_GIAODICH') IS NULL
    CREATE TABLE dbo.PC_GIAODICH (MaGD bigint PRIMARY KEY, Ma varchar(22) NOT NULL, Tien decimal(18,0) NOT NULL,
        KetQua nvarchar(100) NOT NULL, Tao datetime2 NOT NULL DEFAULT SYSDATETIME());
IF OBJECT_ID('dbo.PC_KHO') IS NULL
    CREATE TABLE dbo.PC_KHO (Id int IDENTITY PRIMARY KEY, SanPham int NOT NULL, MaSP nvarchar(30) NOT NULL, Loai nvarchar(50) NOT NULL,
        Truoc int NOT NULL, Sau int NOT NULL, Nguoi nvarchar(50) NOT NULL, GhiChu nvarchar(500), Tao datetime2 NOT NULL DEFAULT SYSDATETIME());
IF OBJECT_ID('dbo.PC_SERIAL') IS NULL
    CREATE TABLE dbo.PC_SERIAL (Seri nvarchar(80) PRIMARY KEY, SanPham int NOT NULL REFERENCES dbo.SANPHAM, ChiTiet int NULL REFERENCES dbo.CHITIETDONHANG,
        TinhTrang nvarchar(40) NOT NULL DEFAULT N'Trong kho', BatDau date, HetHan date, Nguoi nvarchar(50), Tao datetime2 NOT NULL DEFAULT SYSDATETIME());
IF OBJECT_ID('dbo.PC_PHIEU') IS NULL
BEGIN
    CREATE TABLE dbo.PC_PHIEU (Id int IDENTITY PRIMARY KEY, ChiTiet int NOT NULL REFERENCES dbo.CHITIETDONHANG, Loai nvarchar(40) NOT NULL,
        LyDo nvarchar(500) NOT NULL, TrangThai nvarchar(40) NOT NULL DEFAULT N'Chờ duyệt', SoTien decimal(18,0) NOT NULL DEFAULT 0,
        GhiChu nvarchar(500), Nguoi nvarchar(50), Tao datetime2 NOT NULL DEFAULT SYSDATETIME(), Sua datetime2, Dong bit NOT NULL DEFAULT 0);
    CREATE UNIQUE INDEX IX_PC_PHIEU ON dbo.PC_PHIEU(ChiTiet) WHERE Dong=0;
END
IF OBJECT_ID('dbo.PC_BAOHANH') IS NULL
BEGIN
    CREATE TABLE dbo.PC_BAOHANH (Id int IDENTITY PRIMARY KEY, Seri nvarchar(80) NOT NULL REFERENCES dbo.PC_SERIAL, MoTa nvarchar(500) NOT NULL,
        KetQua nvarchar(500), Nguoi nvarchar(50) NOT NULL, Tao datetime2 NOT NULL DEFAULT SYSDATETIME(), Tra datetime2);
    CREATE UNIQUE INDEX IX_PC_BH ON dbo.PC_BAOHANH(Seri) WHERE Tra IS NULL;
END
IF OBJECT_ID('dbo.PC_THICH') IS NULL
    CREATE TABLE dbo.PC_THICH (Khach int REFERENCES dbo.TAIKHOAN, SanPham int REFERENCES dbo.SANPHAM ON DELETE CASCADE,
        Tao datetime2 NOT NULL DEFAULT SYSDATETIME(), PRIMARY KEY(Khach,SanPham));
IF OBJECT_ID('dbo.PC_DANHGIA') IS NULL
    CREATE TABLE dbo.PC_DANHGIA (Khach int REFERENCES dbo.TAIKHOAN, SanPham int REFERENCES dbo.SANPHAM,
        Sao tinyint NOT NULL CHECK(Sao BETWEEN 1 AND 5), NoiDung nvarchar(1000) NOT NULL, Tao datetime2 NOT NULL DEFAULT SYSDATETIME(),
        PRIMARY KEY(Khach,SanPham));
COMMIT;
GO
UPDATE d SET THANG_BH=p.SO_THANG_BAO_HANH FROM dbo.CHITIETDONHANG d JOIN dbo.SANPHAM p ON p.ID_SANPHAM=d.ID_SANPHAM WHERE THANG_BH IS NULL;
GO
CREATE OR ALTER TRIGGER dbo.PC_NhatKyKho ON dbo.SANPHAM AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(SO_LUONG_TON) RETURN;
    IF EXISTS(SELECT 1 FROM inserted i WHERE i.SO_LUONG_TON < (SELECT COUNT(*) FROM dbo.PC_SERIAL s WHERE s.SanPham=i.ID_SANPHAM AND s.TinhTrang=N'Trong kho'))
        THROW 51001, N'Số tồn thấp hơn số serial trong kho. Hãy xuất đúng serial trước.', 1;
    INSERT dbo.PC_KHO(SanPham,MaSP,Loai,Truoc,Sau,Nguoi,GhiChu)
    SELECT i.ID_SANPHAM,i.MA_SAN_PHAM,COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'loai')),IIF(d.ID_SANPHAM IS NULL,N'Tồn đầu',N'Điều chỉnh')),
        ISNULL(d.SO_LUONG_TON,0),i.SO_LUONG_TON,COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'nguoi')),LEFT(ORIGINAL_LOGIN(),50)),
        CONVERT(nvarchar(500),SESSION_CONTEXT(N'ghichu'))
    FROM inserted i LEFT JOIN deleted d ON i.ID_SANPHAM=d.ID_SANPHAM
    WHERE ISNULL(d.SO_LUONG_TON,0)<>i.SO_LUONG_TON OR CONVERT(nvarchar(50),SESSION_CONTEXT(N'loai'))=N'Kiểm kê';
END
GO
