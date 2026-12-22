// src/index.html ko www/ mein copy karta hai aur internet wali libraries ki jagah local copies lagata hai
const fs = require('fs'), path = require('path');
const nm = p => path.join('node_modules', p), out = 'www';
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(path.join(out, 'lib'), { recursive: true });
fs.mkdirSync(path.join(out, 'models'), { recursive: true });
fs.copyFileSync(nm('@vladmandic/face-api/dist/face-api.js'), path.join(out, 'lib/face-api.js'));
fs.copyFileSync(nm('@supabase/supabase-js/dist/umd/supabase.js'), path.join(out, 'lib/supabase.js'));
for (const f of fs.readdirSync(nm('@vladmandic/face-api/model')))
  if (/^(ssd_mobilenetv1|face_landmark_68|face_recognition)_model/.test(f) && !f.includes('tiny'))
    fs.copyFileSync(nm('@vladmandic/face-api/model/' + f), path.join(out, 'models', f));
let h = fs.readFileSync('src/index.html', 'utf8');
const swap = (re, to) => { if (!re.test(h)) throw new Error('Not found: ' + re); h = h.replace(re, to); };
swap(/https:\/\/cdn\.jsdelivr\.net\/npm\/@supabase\/supabase-js@[\d.]+\/dist\/umd\/supabase\.js/, '/lib/supabase.js');
swap(/https:\/\/cdn\.jsdelivr\.net\/npm\/@vladmandic\/face-api@[\d.]+\/dist\/face-api\.js/, '/lib/face-api.js');
swap(/https:\/\/cdn\.jsdelivr\.net\/npm\/@vladmandic\/face-api@[\d.]+\/model\//, '/models/');
fs.writeFileSync(path.join(out, 'index.html'), h);
console.log('www ready:', fs.readdirSync(path.join(out, 'models')).length, 'model files');
