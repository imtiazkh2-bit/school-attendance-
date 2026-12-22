// Android manifest mein camera ki ijazat add karta hai
const fs = require('fs'), f = 'android/app/src/main/AndroidManifest.xml';
let x = fs.readFileSync(f, 'utf8');
if (!x.includes('android.permission.CAMERA')) {
  x = x.replace('</manifest>', '    <uses-permission android:name="android.permission.CAMERA" />\n    <uses-feature android:name="android.hardware.camera" android:required="false" />\n    <uses-feature android:name="android.hardware.camera.front" android:required="false" />\n</manifest>');
  fs.writeFileSync(f, x);
}
if (!x.includes('android.permission.INTERNET')) throw new Error('INTERNET permission missing');
console.log('manifest ok');
