using System;
using System.IO;
using System.IO.Compression;
using System.Data;
using System.Globalization;
using System.Web;
using System.Text;
using System.Xml;
using PdfSharp.Pdf;
using PdfSharp.Drawing;

namespace PCMComputer
{
    public class ExportHandler : IHttpHandler, System.Web.SessionState.IRequiresSessionState
    {
        public bool IsReusable {get{return false;}}
        public void ProcessRequest(HttpContext ctx)
        {
            var user=SecurityHelper.GetCurrentUser();
            var req=ctx.Request;
            var res=ctx.Response;
            res.Cache.SetCacheability(HttpCacheability.Private);
            res.Cache.SetNoStore();
            res.TrySkipIisCustomErrors=true;
            if(user==null){res.StatusCode=401;return;}
            byte[] bytes;
            if(req.QueryString["excel"]=="1"){
                if(!SecurityHelper.IsAdmin()){res.StatusCode=403;return;}
                DateTime start,stop;
                string f=req.QueryString["from"]??"",t=req.QueryString["to"]??"";
                if(!DateTime.TryParseExact(f==""?"1753-01-01":f,"yyyy-MM-dd",CultureInfo.InvariantCulture,DateTimeStyles.None,out start)||
                    !DateTime.TryParseExact(t==""?"9999-12-30":t,"yyyy-MM-dd",CultureInfo.InvariantCulture,DateTimeStyles.None,out stop)||
                    start>stop||start.Year<1753||stop>=DateTime.MaxValue.Date){res.StatusCode=400;return;}
                bytes=Excel(start,stop.AddDays(1));
                res.ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                res.AddHeader("Content-Disposition","attachment; filename=PHANTOM-"+DateTime.Now.ToString("yyyyMMdd")+".xlsx");
            }else{
                var order=DbHelper.GetOrderById(Ops.Num(req.QueryString["id"]));
                if(order==null || (order.UserId!=user.UserId && !SecurityHelper.IsStaffOrAdmin())){res.StatusCode=404;return;}
                bytes=new Invoice().Build(order);
                res.ContentType="application/pdf";
                res.AddHeader("Content-Disposition","attachment; filename=PHANTOM-HD-"+order.OrderId+".pdf");
            }
            res.BinaryWrite(bytes);
        }

        class Invoice
        {
            PdfDocument doc = new PdfDocument();
            XGraphics g;
            double y;
            XFont body, bold, title;
            XBrush ink=new XSolidBrush(XColor.FromArgb(25,39,68)),accent=new XSolidBrush(XColor.FromArgb(49,68,184));
            void Text(string s,double x,double top,XFont font,XBrush brush,bool right=false)
            {
                g.DrawString(s??"",font,brush,new XPoint(right?x-g.MeasureString(s,font).Width:x,top));
            }
            void NextPage()
            {
                if(g!=null)g.Dispose();
                var page=doc.AddPage();page.Size=PdfSharp.PageSize.A4;
                g=XGraphics.FromPdfPage(page);
                g.DrawRectangle(accent,0,0,596,7);
                Text("PHANTOM",36,49,title,accent);
                Text("HÓA ĐƠN BÁN HÀNG",559,48,bold,ink,true);
                g.DrawLine(XPens.LightGray,36,790,559,790);
                Text("PHANTOM   /   PC & GAMING TECH",36,810,body,ink);
                Text("Trang "+doc.PageCount,559,810,body,ink,true);
                y=79;
            }
            void Head()
            {
                g.DrawRectangle(accent,36,y-15,523,24);
                Text("Sản phẩm",44,y,bold,XBrushes.White);Text("SL",344,y,bold,XBrushes.White,true);
                Text("Đơn giá",440,y,bold,XBrushes.White,true);Text("Thành tiền",552,y,bold,XBrushes.White,true);
                y+=28;
            }
            string[] Wrap(string value,double width)
            {
                var result=new System.Collections.Generic.List<string>();
                string line="";
                foreach(var word in (value??"").Split(new[]{' ','\r','\n'},StringSplitOptions.RemoveEmptyEntries)){
                    string candidate=(line+" "+word).Trim();
                    if(g.MeasureString(candidate,body).Width<=width){line=candidate;continue;}
                    if(line!="")result.Add(line);
                    line="";
                    foreach(char ch in word){
                        if(g.MeasureString(line+ch,body).Width>width){result.Add(line);line="";}
                        line+=ch;
                    }
                }
                result.Add(line);return result.ToArray();
            }
            void Sum(string label,decimal n,bool strong)
            {
                Text(label,270,y,strong?bold:body,ink);
                Text(SecurityHelper.FormatCurrency(n),552,y,bold,strong?accent:ink,true);y+=21;
            }
            public byte[] Build(OrderInfo o)
            {
                var opt=new XPdfFontOptions(PdfFontEncoding.Unicode);
                body=new XFont("Arial",10,XFontStyle.Regular,opt);
                bold=new XFont("Arial",10,XFontStyle.Bold,opt);
                title=new XFont("Arial",20,XFontStyle.Bold,opt);
                doc.Info.Title="PHANTOM • "+o.OrderCode;
                NextPage();Text(o.OrderCode,36,y,bold,ink);Text(o.CreatedAt.ToString("dd/MM/yyyy  HH:mm"),559,y,body,ink,true);y+=23;
                Text(o.OrderStatus+"   /   "+Ops.Label(o),36,y,bold,accent);y+=26;
                foreach(var line in Wrap("Người nhận: "+o.ReceiverName+"   /   "+o.ReceiverPhone,515)){Text(line,36,y,body,ink);y+=15;}
                foreach(var line in Wrap("Địa chỉ: "+o.ShippingAddress,515)){Text(line,36,y,body,ink);y+=15;}
                y+=23;Head();
                foreach(var d in o.Details){
                    var lines=Wrap(d.ProductName,270);
                    if(y+lines.Length*14+36>766){NextPage();Head();}
                    Text(d.ProductCode,44,y,bold,accent);
                    Text(d.Quantity.ToString(),344,y,body,ink,true);
                    Text(d.UnitPrice.ToString("N0"),440,y,body,ink,true);
                    Text(d.LineTotal.ToString("N0"),552,y,bold,ink,true);y+=15;
                    foreach(var line in lines){Text(line,44,y,body,ink);y+=14;}
                    g.DrawLine(XPens.LightGray,36,y,559,y);y+=19;
                }
                if(y>648) NextPage();
                Sum("Tạm tính",o.SubTotal,false);Sum("Giảm giá",-o.DiscountAmount,false);
                if(o.Refunded>0)Sum("Đã hoàn",-o.Refunded,false);
                Sum("Tổng cộng",o.TotalAmount-o.Refunded,true);
                y+=16;Text("Chứng từ bán hàng nội bộ • Không thay thế hóa đơn điện tử thuế.",36,y,body,ink);
                g.Dispose();
                using(var ms=new MemoryStream()){doc.Save(ms,false);return ms.ToArray();}
            }
        }

        static void Entry(ZipArchive zip,string name,string content)
        {
            using(var writer=new StreamWriter(zip.CreateEntry(name).Open(),new UTF8Encoding(false)))writer.Write(content);
        }
        const string sheetNs="http://schemas.openxmlformats.org/spreadsheetml/2006/main";
        const string rel="http://schemas.openxmlformats.org/officeDocument/2006/relationships";
        static byte[] Excel(DateTime start,DateTime stop)
        {
            DataTable[] data={
                Ops.Query(@"SELECT MA_DON_HANG [Mã đơn],CONVERT(varchar(16),NGAY_TAO,120) [Ngày tạo],TRANG_THAI_DON_HANG [Trạng thái],
                    IIF(PHUONG_THUC_THANH_TOAN=N'QR',IIF(DA_THU_QR IS NULL,N'QR chờ thu',N'QR đã thu'),N'COD') [Thanh toán],
                    TAM_TINH [Tạm tính],SO_TIEN_GIAM [Giảm giá],TIEN_HOAN [Hoàn tiền],TONG_TIEN [Tổng đơn],
                    IIF(TRANG_THAI_DON_HANG=N'Đã giao',TONG_TIEN-TIEN_HOAN,0) [Doanh thu ròng]
                    FROM dbo.DONHANG WHERE NGAY_TAO>=@p0 AND NGAY_TAO<@p1 ORDER BY ID_DONHANG DESC",start,stop),
                Ops.Query(@"SELECT MA_SAN_PHAM [Mã sản phẩm],TEN_SAN_PHAM [Tên sản phẩm],THUONG_HIEU [Hãng],SO_LUONG_TON [Tồn kho],
                    GIA_BAN [Giá bán],TRANG_THAI [Kinh doanh] FROM dbo.SANPHAM ORDER BY MA_SAN_PHAM"),
                Ops.Query(@"SELECT Id [Phiếu],CONVERT(varchar(16),Tao,120) [Ngày lập],MaSP [Sản phẩm],Loai [Loại],Truoc [Tồn trước],
                    Sau-Truoc [Thay đổi],Sau [Tồn sau],Nguoi [Người lập],GhiChu [Ghi chú] FROM dbo.PC_KHO WHERE Tao>=@p0 AND Tao<@p1 ORDER BY Id DESC",start,stop),
                Ops.Query(@"SELECT o.MA_DON_HANG [Mã đơn],d.MA_SAN_PHAM [Mã SP],r.Loai [Yêu cầu],r.TrangThai [Trạng thái],
                    r.SoTien [Đã hoàn],CONVERT(varchar(16),r.Tao,120) [Ngày lập],r.Nguoi [Người xử lý],r.LyDo [Lý do]
                    FROM dbo.PC_PHIEU r JOIN dbo.CHITIETDONHANG d ON d.ID_CHITIETDONHANG=r.ChiTiet JOIN dbo.DONHANG o ON o.ID_DONHANG=d.ID_DONHANG
                    WHERE r.Tao>=@p0 AND r.Tao<@p1 ORDER BY r.Id DESC",start,stop)
            };
            string[] names={"Đơn hàng","Tồn kho","Nhật ký kho","Đổi trả"};
            int[][] widths={new[]{35,23,25,20,19,18,18,20,23},new[]{26,78,22,16,20,26},new[]{13,23,25,21,15,15,15,22,52},new[]{35,25,19,20,19,23,24,56}};
            using(var ms=new MemoryStream()){
                using(var zip=new ZipArchive(ms,ZipArchiveMode.Create,true)){
                    string types="<Types xmlns='http://schemas.openxmlformats.org/package/2006/content-types'><Default Extension='rels' ContentType='application/vnd.openxmlformats-package.relationships+xml'/><Default Extension='xml' ContentType='application/xml'/><Override PartName='/xl/workbook.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml'/><Override PartName='/xl/styles.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml'/>";
                    string relations="<Relationships xmlns='http://schemas.openxmlformats.org/package/2006/relationships'>";
                    Entry(zip,"_rels/.rels",relations+"<Relationship Id='rId1' Type='"+rel+"/officeDocument' Target='xl/workbook.xml'/></Relationships>");
                    string book="<workbook xmlns='"+sheetNs+"' xmlns:r='"+rel+"'><sheets>";
                    for(int i=0;i<names.Length;i++){
                        int index=i+1;string path="worksheets/sheet"+index+".xml";
                        book+="<sheet name='"+names[i]+"' sheetId='"+index+"' r:id='rId"+index+"'/>";
                        relations+="<Relationship Id='rId"+index+"' Type='"+rel+"/worksheet' Target='"+path+"'/>";
                        types+="<Override PartName='/xl/"+path+"' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml'/>";
                        var b=new StringBuilder("<worksheet xmlns='"+sheetNs+"'><sheetViews><sheetView workbookViewId='0' showGridLines='0'><pane ySplit='2' topLeftCell='A3' activePane='bottomLeft' state='frozen'/></sheetView></sheetViews><cols>");
                        for(int j=0;j<widths[i].Length;j++)b.AppendFormat("<col min='{0}' max='{0}' width='{1}' customWidth='1'/>",j+1,widths[i][j]);
                        string end=((char)('A'+widths[i].Length-1)).ToString();
                        string period=i==1?"Hiện tại "+DateTime.Now.ToString("dd/MM/yyyy HH:mm"):(start.Year==1753?"Từ đầu":start.ToString("dd/MM/yyyy"))+" – "+(stop.Year==9999?"hiện tại":stop.AddDays(-1).ToString("dd/MM/yyyy"));
                        b.Append("</cols><sheetData><row r='1' ht='32' customHeight='1'>");
                        Cell(b,"A1","PHANTOM   /   "+names[i]+"   •   "+period+"   •   VNĐ",1);b.Append("</row><row r='2' ht='25' customHeight='1'>");
                        for(int j=0;j<data[i].Columns.Count;j++)Cell(b,((char)('A'+j))+"2",data[i].Columns[j].ColumnName,2);
                        b.Append("</row>");int n=2;
                        foreach(DataRow row in data[i].Rows){
                            n++;b.Append("<row r='"+n+"'>");
                            for(int j=0;j<row.ItemArray.Length;j++)Cell(b,((char)('A'+j)).ToString()+n,row[j],0);
                            b.Append("</row>");
                        }
                        if(i==0 && n>2){
                            b.Append("<row r='"+(n+1)+"' ht='25' customHeight='1'>");Cell(b,"A"+(n+1),"Tổng theo bộ lọc",2);
                            foreach(char k in "EFGHI"){
                                var value=Convert.ToDecimal(data[i].Compute("SUM(["+data[i].Columns[k-'A'].ColumnName+"])",""));
                                b.Append("<c r='"+k+(n+1)+"' s='4'><f>SUBTOTAL(109,"+k+"3:"+k+n+")</f><v>"+value.ToString(CultureInfo.InvariantCulture)+"</v></c>");
                            }
                            b.Append("</row>");
                        }
                        b.Append("</sheetData><autoFilter ref='A2:"+end+n+"'/><mergeCells count='1'><mergeCell ref='A1:"+end+"1'/></mergeCells></worksheet>");
                        Entry(zip,"xl/"+path,b.ToString());
                    }
                    Entry(zip,"xl/workbook.xml",book+"</sheets></workbook>");
                    Entry(zip,"[Content_Types].xml",types+"</Types>");
                    Entry(zip,"xl/_rels/workbook.xml.rels",relations+"<Relationship Id='styles' Type='"+rel+"/styles' Target='styles.xml'/></Relationships>");
                    Entry(zip,"xl/styles.xml",@"<styleSheet xmlns='"+sheetNs+@"'><fonts count='3'>
                        <font><sz val='11'/><name val='Calibri'/></font><font><b/><color rgb='FFFFFFFF'/><sz val='15'/><name val='Calibri'/></font>
                        <font><b/><color rgb='FFFFFFFF'/><sz val='11'/><name val='Calibri'/></font></fonts>
                        <fills count='4'><fill><patternFill patternType='none'/></fill><fill><patternFill patternType='gray125'/></fill>
                        <fill><patternFill patternType='solid'><fgColor rgb='FF172544'/></patternFill></fill><fill><patternFill patternType='solid'><fgColor rgb='FF364CB4'/></patternFill></fill></fills>
                        <borders count='1'><border/></borders><cellStyleXfs count='1'><xf numFmtId='0' fontId='0' fillId='0' borderId='0'/></cellStyleXfs>
                        <cellXfs count='5'><xf xfId='0' applyAlignment='1'><alignment wrapText='1' vertical='center'/></xf>
                        <xf xfId='0' fontId='1' fillId='2' applyFill='1' applyFont='1'/><xf xfId='0' fontId='2' fillId='3' applyFill='1' applyFont='1'/>
                        <xf xfId='0' numFmtId='3' applyNumberFormat='1'/><xf xfId='0' numFmtId='3' fontId='2' fillId='2' applyNumberFormat='1' applyFill='1' applyFont='1'/></cellXfs>
                        <cellStyles count='1'><cellStyle name='Normal' xfId='0' builtinId='0'/></cellStyles></styleSheet>");
                }
                return ms.ToArray();
            }
        }
        static void Cell(StringBuilder b,string addr,object v,int style)
        {
            if(v is decimal || v is int || v is long)
                b.Append("<c r='"+addr+"' s='3'><v>"+Convert.ToString(v,CultureInfo.InvariantCulture)+"</v></c>");
            else{
                string text=System.Text.RegularExpressions.Regex.Replace(Convert.ToString(v),@"[\x00-\x08\x0B\x0C\x0E-\x1F]","");
                b.Append("<c r='"+addr+"' s='"+style+"' t='inlineStr'><is><t xml:space='preserve'>"+System.Security.SecurityElement.Escape(text)+"</t></is></c>");
            }
        }
    }
}
