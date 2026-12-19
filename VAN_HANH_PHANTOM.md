# PHANTOM - Van hanh sau nang cap

## Thanh toan QR SePay

Khi thử trên máy, xem hướng dẫn QR trong [README](README.md). Khi dùng SePay thật, đăng ký địa chỉ HTTPS của máy chủ với đường dẫn `/SePayWebhook.ashx`. Mỗi môi trường cần cấu hình riêng.

Chon tien vao, JSON, bat gui lai, dung tai khoan BIDV/VA cua PHANTOM va HMAC-SHA256. Khoa HMAC luu tai E:\CV Ung Dung\PHANTOM\sepay-hmac.txt. Khong dua khoa vao Git. Giao dich chi duoc xac nhan khi dung chu ky, timestamp, tai khoan, ma PC, so tien va don chua huy. Giao dich sai duoc luu o tab Doi soat QR.

## Kho, serial va bao hanh

VanHanh.aspx co cac tab Kho hang, Serial, Bao hanh, Doi tra, Lien he, Giao dich QR va Bao cao. Kho co Nhap kho, Xuat kho, Kiem ke va lich su. Serial gan vao hang hoac dong don. Khi giao, han bao hanh bat dau. Khi huy, serial duoc tra lai kho.

Khach chi gui doi tra sau khi don da giao. Nhan vien tiep nhan bao hanh. Quan tri vien xac nhan hoan tat doi hoac tra, nhap ma bien nhan hoan tien va danh dau hang du dieu kien nhap lai kho.

## Yeu thich, danh gia va lien he

Khach dang nhap co the luu yeu thich. Chi khach da nhan dung san pham moi duoc danh gia. Nhan vien ghi chu noi bo va danh dau lien he da xu ly.

## Hoa don va sao luu

Xuat.ashx?id=ID xuat PDF hoa don. Tab Bao cao & sao luu tai XLSX gom Don hang, Ton kho, Nhat ky kho va Doi tra.

Tac vu Windows PHANTOM-PCMComputerDB-Daily chay luc 22:00 hang ngay khi tai khoan cai dat dang nhap. Ban sao .bak nam trong thu muc backup SQL Express. Nhat ky tai E:\CV Ung Dung\PHANTOM\backup.log.

Truoc khi dua len hosting, dung URL webhook HTTPS co dinh, doi mat khau admin, khoa tai khoan mau va dien tap phuc hoi backup.
