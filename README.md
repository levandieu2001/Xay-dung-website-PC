# PHANTOM – Website bán máy tính và linh kiện

Dự án ASP.NET Web Forms (C#, .NET Framework 4.8) dùng SQL Server Express. Nhóm có thể thử thanh toán QR bằng dữ liệu mẫu mà không cần tài khoản SePay.

[Tài liệu phân tích và thiết kế hệ thống PHANTOM](<PHANTOM - Website bán máy tính và linh kiện.docx>)

## Chạy lần đầu với Visual Studio

1. Tải **Code → Download ZIP** rồi giải nén hoặc dùng **Clone a repository**. Mở thư mục chứa `PCMComputer.sln`.
2. Chuẩn bị Visual Studio có **ASP.NET and web development**, .NET Framework 4.8 Targeting Pack, IIS Express và SQL Server Express. Mặc định ứng dụng kết nối `.\SQLEXPRESS` bằng tài khoản Windows.
3. Kết nối SQL Server bằng SSMS, mở [csdl_PCMComputer.sql](csdl_PCMComputer.sql) và chạy toàn bộ tệp trên máy thử. Tệp tạo `PCMComputerDB`, dữ liệu mẫu và các bảng vận hành. Nếu đã có dữ liệu quan trọng trùng tên, hãy sao lưu trước hoặc dùng máy chủ SQL thử riêng. Nếu dùng tên máy chủ khác, sửa `Server=` trong [apps/Web.config](apps/Web.config) cho khớp.
4. Mở [PCMComputer.sln](PCMComputer.sln), chọn `TrangChu.aspx` làm **Start Page** và nhấn **Ctrl + F5**. Dùng địa chỉ IIS Express do Visual Studio mở.

Có thể chạy bằng PowerShell tại thư mục chứa solution sau khi khởi tạo SQL.

```powershell
& "$env:ProgramFiles\IIS Express\iisexpress.exe" "/path:$((Resolve-Path .\apps).Path)" /port:5088 /systray:false
```

Mở [trang chủ](http://localhost:5088/TrangChu.aspx) hoặc [đăng nhập](http://localhost:5088/DangNhap.aspx). Thư viện xuất PDF đã có trong `apps/bin`.

## Kiểm tra trước khi xóa sản phẩm

Trong **Quản trị → Sản phẩm**, nếu còn đơn chưa giao xong hoặc chưa hủy, hệ thống chặn cả thao tác xóa và chuyển sang **Ngừng kinh doanh**. Bấm **Xem đơn cần xử lý** để xem các đơn liên quan. Admin có thể hủy từng đơn đủ điều kiện hoặc chờ giao xong rồi thử lại. Web không tự hủy đơn.

Nếu sản phẩm đã có chi tiết đơn hàng, serial hoặc đánh giá, thao tác xóa chỉ ngừng bán để giữ lịch sử. Sản phẩm chưa có các dữ liệu này sẽ được xóa hẳn.

## Tài khoản và mã giảm giá mẫu

| Phân hệ / Vai trò | Tên đăng nhập | Mật khẩu | Trang điều hướng | Ghi chú |
| :--- | :--- | :--- | :--- | :--- |
| **Quản trị viên** | `admin` | `123456` | `QuanTri.aspx` | Toàn quyền quản lý hệ thống & thống kê doanh thu (`UC09` – `UC14`) |
| **nhân viên** | `staff` | `123456` | `NhanVien.aspx` | Xử lý đơn hàng (`UC11`) & kiểm tra tồn kho, cập nhật mô tả sản phẩm (`UC09`) |
| **Khách hàng** | `khachhang` | `123456` | `TrangChu.aspx` | Mua sắm, giỏ hàng, áp mã khuyến mãi, đặt hàng COD hoặc QR, theo dõi & hủy đơn |
| **Tài khoản bị khóa** | `userlocked` | `123456` | *(Từ chối)* | Dùng để kiểm thử luồng ngoại lệ tài khoản bị khóa (`UC02`) |

Khi đăng ký, dùng số điện thoại gồm đúng 10 chữ số, bắt đầu bằng 0. Mỗi tài khoản cần tên đăng nhập, email và số điện thoại riêng.

### Mã giảm giá / Khuyến mãi mẫu (`UC13`, `UC16`)
- **`PCM500K`**: Giảm trực tiếp **500.000 đ** cho đơn hàng từ 10.000.000 đ.
- **`GIAM5`**: Giảm **5%** (tối đa 1.500.000 đ) cho đơn hàng từ 5.000.000 đ.
- **`NEWUSER`**: Giảm trực tiếp **200.000 đ** cho đơn hàng từ 1.000.000 đ.
- **`HETHAN`**: Mã đã hết hạn (dùng để kiểm thử luồng ngoại lệ `UC16`).

---

## Thử thanh toán QR

Đăng nhập bằng **khachhang**, chọn **Mua ngay**, nhập thông tin nhận hàng, chọn QR và đặt hàng. Khi thấy **Chế độ thử nghiệm**, bấm **Mô phỏng SePay nhận tiền** rồi kiểm tra trạng thái trong **Đơn hàng của tôi**. Không chuyển tiền thật khi thử.

Chế độ `Auto` tự chuyển sang thử nghiệm khi thiếu tệp cấu hình ngân hàng hoặc khóa ký. Nếu máy đã có cấu hình thật, đặt `PhantomPaymentMode` thành `Test` trước khi thử. Với môi trường bán hàng thật, dùng `Live` và thay toàn bộ thông tin đăng nhập mẫu.

## Kiểm tra các chức năng khác

- **Khách hàng** có thể so sánh, lưu yêu thích, đặt hàng, đánh giá sản phẩm đã nhận và gửi yêu cầu đổi trả.
- **Nhân viên và quản trị viên** vào [Vận hành](http://localhost:5088/VanHanh.aspx) để thử kho, serial, bảo hành, đổi trả, liên hệ, đối soát QR và xuất báo cáo theo quyền.
- Xem [hướng dẫn vận hành](VAN_HANH_PHANTOM.md) và [kết quả kiểm thử](KIEM_THU_VAN_HANH.md). Các công cụ trong `tools` là tùy chọn. Không cần cài lịch sao lưu hoặc mở webhook công khai để thử QR.
