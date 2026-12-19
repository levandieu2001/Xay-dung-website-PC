// Run with Node.js on the POS computer. Only the dedicated POST route is forwarded.
const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { spawn } = require('child_process');
const local = process.argv.includes('--local-only');
const binary = String.raw`E:\TokLive\tools\cloudflared\cloudflared.exe`;
const route = '/SePayWebhook.ashx';
const hash = '341deda3db5ec498a0482254d6c38c0b7cf01a30c37bb5dd95d2216d08955e35';
const folder = path.join(process.env.LOCALAPPDATA, 'PHANTOM');
let tunnel;

function reply(res, status, accepted = false) {
    if (res.writableEnded) return;
    res.writeHead(status, {'Content-Type': 'application/json', 'Cache-Control': 'no-store'});
    res.end(JSON.stringify({success: accepted}));
}

const relay = http.createServer((req, res) => {
    if (req.url !== route || req.method !== 'POST') return reply(res, 404);
    const stamp = req.headers['x-sepay-timestamp'];
    const signature = req.headers['x-sepay-signature'];
    if (!/^\d{1,12}$/.test(stamp || '') || !/^sha256=[a-f0-9]{64}$/i.test(signature || ''))
        return reply(res, 401);
    if (!/^application\/json(?:\s*;|$)/i.test(req.headers['content-type'] || '')) return reply(res, 415);
    const chunks = [];
    let size = 0;
    req.on('data', part => {
        size += part.length;
        if (size > 65536) return reply(res, 413);
        chunks.push(part);
    });
    req.on('error', () => reply(res, 400));
    req.on('end', () => {
        if (res.writableEnded) return;
        if (Math.abs(Date.now()/1000-Number(stamp)) > 300) return reply(res, 401);
        const key = fs.readFileSync('E:\\CV Ung Dung\\PHANTOM\\sepay-hmac.txt','utf8').trim();
        const digest = crypto.createHmac('sha256',key).update(stamp+'.').update(Buffer.concat(chunks)).digest();
        if (!crypto.timingSafeEqual(digest,Buffer.from(signature.slice(7),'hex'))) return reply(res,401);
        const request = http.request({
            host: '127.0.0.1', port: 5088, path: route, method: 'POST',
            headers: {Host: 'localhost:5088', 'Content-Type': 'application/json',
                'Content-Length': size, 'X-SePay-Timestamp': stamp, 'X-SePay-Signature': signature}
        }, response => {
            let body = '';
            response.setEncoding('utf8');
            response.on('data', part => { if (body.length < 2048) body += part; });
            response.on('error', () => reply(res, 502));
            response.on('end', () => {
                let ok = false;
                try { ok = response.statusCode === 200 && JSON.parse(body).success === true; } catch {}
                reply(res, ok ? 200 : response.statusCode === 401 ? 401 : 502, ok);
            });
        });
        request.setTimeout(12000, () => request.destroy());
        request.on('error', () => reply(res, 502));
        request.end(Buffer.concat(chunks));
    });
});

relay.requestTimeout = 15000;
relay.headersTimeout = 10000;
relay.maxConnections = 32;
relay.listen(0, '127.0.0.1', () => {
    const target = '127.0.0.1:' + relay.address().port;
    if (local) return console.log('http://' + target + route);
    if (!fs.existsSync(binary) || crypto.createHash('sha256').update(fs.readFileSync(binary)).digest('hex') !== hash)
        throw new Error('Không tìm thấy bản cloudflared đã kiểm tra của TokLive.');
    if (!fs.existsSync('E:\\CV Ung Dung\\PHANTOM\\sepay-hmac.txt')) throw new Error('Thiếu khóa HMAC của PHANTOM.');
    fs.mkdirSync(folder, {recursive:true});
    const config = path.join(folder, 'pc-empty.yml');
    fs.writeFileSync(config, '{}\n');
    tunnel = spawn(binary, ['tunnel', '--no-autoupdate', '--config', config, '--url', 'http://' + target,
        '--http-host-header', target, '--protocol', 'http2'], {windowsHide: true});
    let printed = false;
    const timeout = setTimeout(() => {
        console.error('Không tạo được URL sau 60 giây. Kiểm tra mạng rồi thử lại.');
        tunnel.kill();
    }, 60000);
    function inspect(data) {
        const match = data.toString().match(/https:\/\/[a-z0-9-]+\.trycloudflare\.com/);
        if (printed || !match) return;
        printed = true;
        clearTimeout(timeout);
        console.log(match[0] + route);
        console.log('Giữ cửa sổ này mở. Nhấn Ctrl+C để dừng đường dẫn tạm.');
    }
    tunnel.stdout.on('data', inspect);
    tunnel.stderr.on('data', inspect);
    tunnel.on('exit', () => { clearTimeout(timeout); relay.close(); });
});
process.on('exit', () => { if (tunnel && tunnel.exitCode === null) tunnel.kill(); });
process.on('SIGINT', () => process.exit());
process.on('SIGTERM', () => process.exit());
