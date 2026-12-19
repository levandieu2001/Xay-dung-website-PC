# PHANTOM · Kết quả kiểm thử vận hành

Kiểm tra ngày 19/12/2026 trên Windows, IIS Express, .NET Framework 4.8 và SQL Server Express. Dự án chạy tại [trang chủ](http://localhost:5088/TrangChu.aspx). Cơ sở dữ liệu chính là `PCMComputerDB` trên `.\SQLEXPRESS`. Các thao tác ghi dùng một bản sao ứng dụng và cơ sở dữ liệu thử riêng được khởi tạo từ tập lệnh SQL của dự án.

## Kết quả trước khi bổ sung các chức năng vận hành

| Phạm vi | Cách kiểm tra và kết quả |
| --- | --- |
| Biên dịch và truy cập | Biên dịch bằng aspnet_compiler thành công. Đã mở 14 trang danh mục, kiểm tra tiêu đề của 85 trang chi tiết và mã HTTP của 118 tài nguyên nội bộ. |
| Khách hàng | Đăng ký, từ chối tài khoản trùng, đăng nhập bằng tên và email, cập nhật hồ sơ, đổi mật khẩu, khóa phiên cũ và đăng xuất đều đạt. |
| Địa chỉ | Thêm, sửa, đặt mặc định, xóa và điền tên người nhận ở bước thanh toán đều đạt. Chrome tải được danh sách 34 tỉnh, thành. Khi chặn dịch vụ ngoài trên bản thử, vẫn nhập và lưu được địa chỉ thủ công. |
| Chọn hàng | Tìm kiếm, gợi ý, lọc hãng và giá, so sánh hai sản phẩm, thêm nhanh, đổi số lượng, xóa từng món và xóa cả giỏ đều đạt. Chrome hiện thông báo khi vượt tồn. |
| Đặt hàng | Đặt COD, xác nhận giá, áp mã giảm tiền, giảm theo phần trăm có trần, combo đủ và thiếu sản phẩm, từ chối mã hết hạn, chặn gửi giỏ cũ sau khi thay đổi ở tab khác đều đạt. |
| Đơn hàng | Đã thử xem chi tiết, lọc đơn, chuyển trạng thái đến khi giao xong, chặn hủy khi đã vận chuyển, kiểm tra lịch sử và chặn khách hủy đơn của người khác. |
| Nhân viên và quản trị | Đã thử thêm, sửa, xóa danh mục, sản phẩm, khuyến mãi, chặn xóa danh mục còn hàng, ngừng bán sản phẩm có lịch sử, cập nhật giá và tồn, chặn ghi đè số tồn cũ, đổi quyền và khóa tài khoản. |
| Báo cáo | Chrome hiển thị 4 biểu đồ. Đã đối chiếu tổng theo ngày và danh mục với SQL. Trên dữ liệu chính, 2 đơn đã giao có doanh thu 56.389.000 đồng. Bộ lọc dùng ngày tạo đơn. Giảm giá được phân bổ theo giá trị từng dòng. |
| Liên hệ | Đã xác nhận dữ liệu gửi từ biểu mẫu được ghi vào bảng LIENHE trên bản thử. Chưa có quy trình phân công và theo dõi phản hồi trong trang quản trị. |

## Các tình huống đồng thời đã thử

- Bốn phiên đặt mua một sản phẩm còn đúng một chiếc. Chỉ một đơn thành công, tồn còn 0.
- Bốn giỏ khác nhau cùng dùng một mã còn một lượt. Chỉ một đơn dùng được mã.
- Bốn phiên đặt cùng hai sản phẩm theo thứ tự thêm giỏ khác nhau khi đủ tồn. Cả bốn đơn thành công và có mã riêng.
- Hai phiên cùng hủy một đơn. Kho và lượt mã được hoàn đúng một lần.
- Khi nhân viên mở biểu mẫu trước lúc tồn kho thay đổi, thao tác lưu bằng số tồn cũ bị từ chối.

## Trước khi nhận đơn thật

1. Tạo tài khoản quản trị riêng, đổi mật khẩu hoặc khóa toàn bộ tài khoản mẫu. Tài khoản mới và mật khẩu đổi mới dùng PBKDF2. Tài khoản cũ vẫn dùng định dạng cũ tới khi đổi mật khẩu.
2. Kiểm tra trên hosting dự kiến với HTTPS, quyền tài khoản SQL, giới hạn đăng nhập và rà soát bảo vệ các biểu mẫu. Tắt dữ liệu mẫu ở môi trường bán thật.
3. Lên lịch sao lưu ngoài máy chủ, phục hồi thử sang cơ sở dữ liệu riêng và kiểm tra số đơn, tồn kho, doanh thu. Thiết lập ghi lỗi và cảnh báo khi web hoặc SQL ngừng đáp ứng.
4. Kiểm thử nhiều người dùng theo tải dự kiến, khởi động lại ứng dụng, mất kết nối và phục hồi. Giỏ hàng hiện lưu trong phiên InProc nên có thể mất khi ứng dụng khởi động lại.
5. Xác nhận quy tắc nghiệp vụ với cửa hàng. Bản thử ban đầu hoàn lượt mã khi hủy, tính doanh thu đơn đã giao theo ngày tạo đơn và chỉ hỗ trợ thanh toán COD.

## Đề xuất tại thời điểm kiểm thử ban đầu

Các mục kho, serial, bảo hành, đổi trả, xử lý liên hệ và xuất báo cáo đã được bổ sung sau đợt kiểm thử này. Xem [hướng dẫn vận hành](VAN_HANH_PHANTOM.md).

1. Phiếu nhập, xuất, điều chỉnh và kiểm kê có người thực hiện, lý do, số lượng trước và sau. Với máy tính, lưu số serial để tra cứu bảo hành.
2. Quy trình đổi trả, hoàn tiền, xử lý giao thất bại và ghi nhận hàng nhập lại kho.
3. Khôi phục mật khẩu, thông báo trạng thái đơn và hộp thư xử lý yêu cầu liên hệ.
4. Lưu giỏ hàng theo tài khoản và xuất báo cáo đối soát theo ngày giao hoặc ngày thu tiền nếu cửa hàng cần.

Phạm vi đã kiểm tra là các luồng chính và tình huống kể trên. Chưa kiểm thử tải lớn, thời gian chạy dài, phục hồi thảm họa, mọi thiết bị hoặc một môi trường hosting thực tế.
