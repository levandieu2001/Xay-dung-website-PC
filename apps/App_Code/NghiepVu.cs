using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Text.RegularExpressions;

namespace PCMComputer
{
    public static partial class Ops
    {
        static string Field(string key) { return (HttpContext.Current.Request.Form[key]??"").Trim(); }
        static string Note(string key,int len)
        {
            var value=Field(key);
            Check(value.Length>0 && value.Length<=len,"Vui lòng nhập nội dung từ 1 đến "+len+" ký tự.");
            return value;
        }
        public static void VerifyForm()
        {
            Check(HttpContext.Current.Request.HttpMethod=="POST" && Field("phToken")==Token(),"Phiên đã thay đổi, hãy tải lại trang.");
        }
        public static string Action()
        {
            VerifyForm();
            var u=SecurityHelper.GetCurrentUser();
            Check(u!=null,"Hãy đăng nhập lại.");
            var who=u.Username;
            var a=Field("op").Split(':');
            var action=a[0];
            int id=a.Length>1?Num(a[1]):0;
            bool staff=SecurityHelper.IsStaffOrAdmin();
            if(action=="preRefund"){
                Check(u.Role=="Admin" && Field("confirmRefund"+id)=="1","Cần quản trị viên xác nhận đã hoàn lại tiền.");
                string message;
                Check(DbHelper.UpdateOrderStatus(id,"Đã hủy",who,"Đã hoàn khoản QR trước giao hàng. Biên nhận "+Note("receipt"+id,200),false,out message,true),message);
                return "Đã ghi nhận hoàn tiền QR, hủy đơn và hoàn kho.";
            }
            using (var c=DbHelper.GetConnection())
            {
                c.Open();
                using (var t=c.BeginTransaction())
                {
                    string result="Đã cập nhật.";
                    if(action=="like" || action=="unlike" || action=="review" || action=="removeReview")
                    {
                        Check(Run(c,t,"SELECT 1 FROM dbo.SANPHAM WITH(UPDLOCK) WHERE ID_SANPHAM=@p0",id).Rows.Count==1,"Sản phẩm không tồn tại.");
                        if(action=="like"){
                            Run(c,t,@"IF NOT EXISTS(SELECT 1 FROM dbo.PC_THICH WHERE SanPham=@p0 AND Khach=@p1)
                                INSERT dbo.PC_THICH(Khach,SanPham) VALUES(@p1,@p0)",id,u.UserId);
                            result="Đã thêm vào danh sách yêu thích.";
                        }else if(action=="unlike"){
                            Run(c,t,"DELETE dbo.PC_THICH WHERE SanPham=@p0 AND Khach=@p1",id,u.UserId);
                            result="Đã bỏ khỏi danh sách yêu thích.";
                        }else if(action=="removeReview"){
                            Run(c,t,"DELETE dbo.PC_DANHGIA WHERE SanPham=@p0 AND Khach=@p1",id,u.UserId);
                            result="Đã xóa đánh giá.";
                        }else{
                            int stars=Num(Field("stars"));
                            Check(stars>=1 && stars<=5,"Hãy chọn từ 1 đến 5 sao.");
                            Check(Run(c,t,Eligible,id,u.UserId).Rows.Count>0,"Bạn chỉ có thể đánh giá sau khi đã nhận hàng.");
                            Run(c,t,@"UPDATE dbo.PC_DANHGIA SET Sao=@p2,NoiDung=@p3,Tao=GETDATE() WHERE SanPham=@p0 AND Khach=@p1;
                                IF @@ROWCOUNT=0 INSERT dbo.PC_DANHGIA(SanPham,Khach,Sao,NoiDung) VALUES(@p0,@p1,@p2,@p3)",id,u.UserId,stars,Note("comment",1000));
                            result="Đã đăng đánh giá của bạn.";
                        }
                    }
                    else if(action=="request"){
                        string kind=Field("kind"+id);
                        Check(kind=="Trả hàng" || kind=="Đổi hàng","Loại yêu cầu không hợp lệ.");
                        var line=Run(c,t,@"SELECT o.ID_DONHANG FROM dbo.DONHANG o WITH(UPDLOCK)
                          JOIN dbo.CHITIETDONHANG d ON d.ID_DONHANG=o.ID_DONHANG
                          WHERE d.ID_CHITIETDONHANG=@p0 AND o.ID_TAIKHOAN=@p1 AND o.TRANG_THAI_DON_HANG=N'Đã giao'",id,u.UserId);
                        Check(line.Rows.Count==1,"Chỉ chủ đơn đã giao có thể yêu cầu đổi trả.");
                        Check(Run(c,t,@"SELECT 1 FROM dbo.PC_PHIEU WHERE ChiTiet=@p0 AND (Dong=0 OR (Loai=N'Trả hàng' AND TrangThai=N'Hoàn tất'))",id).Rows.Count==0,
                            "Sản phẩm này đang xử lý hoặc đã hoàn tiền.");
                        Run(c,t,@"INSERT dbo.PC_PHIEU(ChiTiet,Loai,LyDo) VALUES(@p0,@p1,@p2)",id,kind,Note("reason"+id,500));
                        result="Đã gửi yêu cầu. Theo dõi tiến độ bên dưới.";
                    }
                    else
                    {
                        Check(staff,"Bạn không có quyền xử lý yêu cầu này.");
                        if(action=="stock") result=Stock(c,t,who);
                        else if(action=="attach") result=Assign(c,t,who);
                        else if(action=="openWarranty"){
                            string sn=Note("sn",80);
                            Check(Run(c,t,@"SELECT 1 FROM dbo.PC_SERIAL WITH(UPDLOCK) WHERE Seri=@p0 AND TinhTrang=N'Đã bán' AND HetHan>=CAST(GETDATE() AS date)
                                AND NOT EXISTS (SELECT 1 FROM dbo.PC_BAOHANH WHERE Seri=@p0 AND Tra IS NULL)",sn).Rows.Count==1,"Serial chưa bán, hết hạn hoặc đã có phiếu bảo hành đang mở.");
                            Run(c,t,"INSERT dbo.PC_BAOHANH(Seri,MoTa,Nguoi) VALUES(@p0,@p1,@p2)",sn,Note("fault",500),who);
                            result="Đã tiếp nhận bảo hành.";
                        }else if(action=="closeWarranty"){
                            Check(Run(c,t,@"UPDATE dbo.PC_BAOHANH SET Tra=GETDATE(),KetQua=@p1,Nguoi=@p2 OUTPUT inserted.Id WHERE Id=@p0 AND Tra IS NULL",
                                id,Note("answer"+id,500),who).Rows.Count==1,"Phiếu đã đóng hoặc không tồn tại.");
                            result="Đã ghi nhận trả máy cho khách.";
                        }else if(action=="contact" || action=="done"){
                            Check(Run(c,t,@"UPDATE dbo.LIENHE SET DA_XU_LY=@p1,NHAN_VIEN=@p2,GHI_CHU_NV=@p3,CAP_NHAT=GETDATE() OUTPUT inserted.ID_LIENHE WHERE ID_LIENHE=@p0",
                                id,action=="done",who,Note("answer"+id,1000)).Rows.Count==1,"Không tìm thấy liên hệ.");
                            result="Đã lưu ghi chú nội bộ và trạng thái liên hệ.";
                        }else if(action=="accept" || action=="reject" || action=="finish"){
                            result=Return(c,t,u,action,id);
                        }else throw new InvalidOperationException("Thao tác không hợp lệ.");
                    }
                    t.Commit();
                    return result;
                }
            }
        }

        public const string Eligible=@"SELECT TOP 1 1 FROM dbo.DONHANG o JOIN dbo.CHITIETDONHANG d ON o.ID_DONHANG=d.ID_DONHANG
            WHERE d.ID_SANPHAM=@p0 AND o.ID_TAIKHOAN=@p1 AND o.TRANG_THAI_DON_HANG=N'Đã giao'";

        static string Stock(SqlConnection c,SqlTransaction t,string who)
        {
            int pid=Num(Field("product")),qty;
            string mode=Field("mode");
            Check(mode=="Nhập kho" || mode=="Xuất kho" || mode=="Kiểm kê","Loại phiếu không hợp lệ.");
            Check(int.TryParse(Field("qty"),out qty) && qty>=0 && qty<=1000000 && (qty>0 || mode=="Kiểm kê"),"Số lượng không hợp lệ.");
            string note=Note("note",500);
            var list=Field("serials").Split(new[]{',','\n','\r',';'},StringSplitOptions.RemoveEmptyEntries).Select(x=>x.Trim().ToUpperInvariant()).Where(x=>x.Length>0).ToList();
            Check(list.Count<=200 && list.Distinct().Count()==list.Count && list.All(ValidSerial),"Nhập tối đa 200 serial khác nhau. Chỉ dùng chữ, số, dấu chấm, gạch ngang và gạch dưới.");
            Check(list.Count<=qty && (mode!="Kiểm kê" || list.Count==0),"Số serial vượt số lượng hoặc bạn đang dùng phiếu kiểm kê.");
            var r=Run(c,t,"SELECT SO_LUONG_TON FROM dbo.SANPHAM WITH(UPDLOCK) WHERE ID_SANPHAM=@p0",pid);
            Check(r.Rows.Count==1,"Hãy chọn sản phẩm.");
            int old=(int)r.Rows[0][0];
            if(mode=="Kiểm kê") Check(Field("expected")==old.ToString(),"Tồn kho đã thay đổi. Kiểm đếm lại trước khi lưu.");
            long next=mode=="Kiểm kê"?qty:mode=="Nhập kho"?(long)old+qty:old-qty;
            Check(next>=0 && next<=int.MaxValue,"Số lượng xuất vượt tồn hoặc tồn kho quá lớn.");
            foreach(string serial in list){
                if(mode=="Nhập kho")
                    Run(c,t,"INSERT dbo.PC_SERIAL(Seri,SanPham,Nguoi) VALUES(@p0,@p1,@p2)",serial,pid,who);
                else
                    Check(Run(c,t,@"UPDATE dbo.PC_SERIAL SET TinhTrang=N'Đã xuất',Nguoi=@p2 OUTPUT inserted.Seri
                        WHERE Seri=@p0 AND SanPham=@p1 AND TinhTrang=N'Trong kho'",serial,pid,who).Rows.Count==1,"Không tìm thấy serial trong kho đúng sản phẩm.");
            }
            Check((int)Run(c,t,"SELECT COUNT(*) FROM dbo.PC_SERIAL WHERE SanPham=@p0 AND TinhTrang=N'Trong kho'",pid).Rows[0][0]<=next,
                "Có máy đã gắn serial. Hãy xuất đúng serial trước khi giảm tồn.");
            StockContext(c,t,mode,who,note);
            Run(c,t,"UPDATE dbo.SANPHAM SET SO_LUONG_TON=@p0 WHERE ID_SANPHAM=@p1",(int)next,pid);
            return mode+" thành công. Tồn kho từ "+old+" thành "+next+".";
        }

        static bool ValidSerial(string v){return Regex.IsMatch(v,@"^[A-Z0-9._-]{1,80}$");}

        static string Assign(SqlConnection c,SqlTransaction t,string who)
        {
            string sn=Note("sn",80).ToUpperInvariant();
            int pid=Num(Field("product"));
            Check(ValidSerial(sn),"Serial chỉ chứa chữ, số, dấu chấm, gạch ngang hoặc gạch dưới.");
            string code=Field("orderCode");
            if(code==""){
                var stock=Run(c,t,@"SELECT SO_LUONG_TON FROM dbo.SANPHAM WITH(UPDLOCK) WHERE ID_SANPHAM=@p0",pid);
                Check(stock.Rows.Count>0 && (int)stock.Rows[0][0]>(int)Run(c,t,"SELECT COUNT(*) FROM dbo.PC_SERIAL WHERE SanPham=@p0 AND TinhTrang=N'Trong kho'",pid).Rows[0][0],"Không còn chỗ trống cho serial trong kho.");
                Run(c,t,"INSERT dbo.PC_SERIAL(Seri,SanPham,Nguoi) VALUES(@p0,@p1,@p2)",sn,pid,who);
                return "Đã gắn serial cho hàng có sẵn.";
            }
            var lines=Run(c,t,@"SELECT d.ID_CHITIETDONHANG,d.SO_LUONG,d.THANG_BH,o.NGAY_CAP_NHAT,o.TRANG_THAI_DON_HANG
                FROM dbo.DONHANG o WITH(UPDLOCK) JOIN dbo.CHITIETDONHANG d ON o.ID_DONHANG=d.ID_DONHANG
                WHERE o.MA_DON_HANG=@p0 AND d.ID_SANPHAM=@p1 AND o.TRANG_THAI_DON_HANG<>N'Đã hủy'
                AND NOT EXISTS(SELECT 1 FROM dbo.PC_PHIEU r WHERE r.ChiTiet=d.ID_CHITIETDONHANG AND r.Loai=N'Trả hàng' AND r.TrangThai=N'Hoàn tất')",code,pid);
            Check(lines.Rows.Count==1,"Mã đơn và sản phẩm không khớp hoặc đơn đã hủy/trả.");
            var d=lines.Rows[0];
            Check((int)Run(c,t,"SELECT COUNT(*) FROM dbo.PC_SERIAL WHERE ChiTiet=@p0 AND TinhTrang IN (N'Đã bán',N'Giữ cho đơn')",d[0]).Rows[0][0]<(int)d[1],"Dòng hàng đã đủ serial.");
            bool sold=d[4].ToString()=="Đã giao";
            Run(c,t,@"INSERT dbo.PC_SERIAL(Seri,SanPham,ChiTiet,TinhTrang,BatDau,HetHan,Nguoi)
                VALUES(@p0,@p1,@p2,@p3,@p4,DATEADD(month,@p5,CAST(@p4 AS datetime2)),@p6)",
                sn,pid,d[0],sold?"Đã bán":"Giữ cho đơn",sold?d[3]:DBNull.Value,d[2],who);
            return "Đã gắn serial với đơn hàng.";
        }

        static string Return(SqlConnection c,SqlTransaction t,UserInfo u,string action,int id)
        {
            var rows=Run(c,t,@"SELECT r.*,d.ID_SANPHAM,d.SO_LUONG,d.ID_DONHANG,o.MA_DON_HANG,o.TONG_TIEN,o.TIEN_HOAN,
                    ISNULL(ROUND(CAST(x.total AS decimal(19,2))*o.TONG_TIEN/NULLIF(o.TAM_TINH,0),0)-
                    ROUND((CAST(x.total AS decimal(19,2))-d.THANH_TIEN)*o.TONG_TIEN/NULLIF(o.TAM_TINH,0),0),0) net
                FROM dbo.PC_PHIEU r WITH(UPDLOCK) JOIN dbo.CHITIETDONHANG d ON d.ID_CHITIETDONHANG=r.ChiTiet
                JOIN dbo.DONHANG o WITH(UPDLOCK) ON d.ID_DONHANG=o.ID_DONHANG
                CROSS APPLY(SELECT SUM(z.THANH_TIEN) total FROM dbo.CHITIETDONHANG z WHERE z.ID_DONHANG=d.ID_DONHANG AND z.ID_CHITIETDONHANG<=r.ChiTiet)x
                WHERE r.Id=@p0 AND r.Dong=0 AND o.TRANG_THAI_DON_HANG=N'Đã giao'",id);
            Check(rows.Rows.Count==1,"Phiếu đã đóng hoặc không tồn tại.");
            var r=rows.Rows[0];
            string detail=Note("answer"+id,500);
            string state=action=="reject"?"Từ chối":action=="accept"?"Đã duyệt":"Hoàn tất";
            decimal money=0;
            Check(action=="reject" || (action=="accept" && r["TrangThai"].ToString()=="Chờ duyệt") ||
                  (action=="finish" && r["TrangThai"].ToString()=="Đã duyệt"),"Trạng thái phiếu đã thay đổi.");
            if(action=="finish")
            {
                Check(u.Role=="Admin" && Field("confirmed"+id)=="1","Quản trị viên cần xác nhận đã nhận hàng và thực hiện đổi hoặc hoàn tiền.");
                bool refund=r["Loai"].ToString()=="Trả hàng", restock=Field("restock"+id)=="1";
                int pid=(int)r["ID_SANPHAM"],qty=(int)r["SO_LUONG"];
                var stock=Run(c,t,"SELECT SO_LUONG_TON FROM dbo.SANPHAM WITH(UPDLOCK) WHERE ID_SANPHAM=@p0",pid);
                Check(refund || (int)stock.Rows[0][0]>=qty,"Không đủ máy thay thế để đổi.");
                Check(Run(c,t,@"SELECT 1 FROM dbo.PC_SERIAL s JOIN dbo.PC_BAOHANH b ON b.Seri=s.Seri WHERE s.ChiTiet=@p0 AND b.Tra IS NULL",r["ChiTiet"]).Rows.Count==0,"Hãy đóng phiếu bảo hành trước khi đổi trả.");
                if(refund){
                    money=(decimal)r["net"];
                    Check(money>=0 && money+(decimal)r["TIEN_HOAN"]<=(decimal)r["TONG_TIEN"],"Số tiền hoàn không hợp lệ.");
                    Check(Field("amount"+id)==money.ToString("0"),"Số tiền hoàn cần đúng "+SecurityHelper.FormatCurrency(money)+".");
                    Run(c,t,"UPDATE dbo.DONHANG SET TIEN_HOAN=TIEN_HOAN+@p0 WHERE ID_DONHANG=@p1",money,r["ID_DONHANG"]);
                }
                else
                {
                    Run(c,t,@"DECLARE @month int=(SELECT THANG_BH FROM dbo.CHITIETDONHANG WHERE ID_CHITIETDONHANG=@p0);
                        UPDATE dbo.PC_SERIAL SET TinhTrang=N'Đã đổi' WHERE ChiTiet=@p0 AND TinhTrang=N'Đã bán';
                        ;WITH picks AS(SELECT TOP (@p2) * FROM dbo.PC_SERIAL WITH(UPDLOCK) WHERE SanPham=@p1 AND TinhTrang=N'Trong kho' ORDER BY Tao,Seri)
                        UPDATE picks SET ChiTiet=@p0,TinhTrang=N'Đã bán',BatDau=GETDATE(),HetHan=DATEADD(month,@month,GETDATE());",r["ChiTiet"],pid,qty);
                    StockContext(c,t,"Xuất đổi",u.Username,r["MA_DON_HANG"].ToString());
                    Run(c,t,"UPDATE dbo.SANPHAM SET SO_LUONG_TON=SO_LUONG_TON-@p0 WHERE ID_SANPHAM=@p1",qty,pid);
                }
                Run(c,t,@"UPDATE dbo.PC_SERIAL SET TinhTrang=IIF(@p1=1,N'Trong kho',N'Chờ kiểm tra'),
                    ChiTiet=IIF(@p1=1,NULL,ChiTiet),BatDau=NULL,HetHan=NULL WHERE ChiTiet=@p0 AND TinhTrang=@p2",r["ChiTiet"],restock,refund?"Đã bán":"Đã đổi");
                StockContext(c,t,"Nhận trả",u.Username,r["MA_DON_HANG"].ToString());
                Run(c,t,@"UPDATE dbo.SANPHAM SET SO_LUONG_TON=SO_LUONG_TON+@p0,
                    SO_LUONG_DA_BAN=IIF(SO_LUONG_DA_BAN>=@p1,SO_LUONG_DA_BAN-@p1,0) WHERE ID_SANPHAM=@p2",restock?qty:0,refund?qty:0,pid);
            }
            Run(c,t,"UPDATE dbo.PC_PHIEU SET TrangThai=@p0,SoTien=@p1,GhiChu=@p2,Nguoi=@p3,Sua=GETDATE(),Dong=@p4 WHERE Id=@p5",
                state,money,detail,u.Username,action!="accept",id);
            return "Đã cập nhật phiếu #"+id+" · "+state+".";
        }
    }
}
