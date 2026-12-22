# School Attendance (Face Recognition) — Web + Android APK

Data poora Supabase mein save hota hai. Har user apna email/password bana kar login karta hai aur sirf apna data dekhta hai.

## 1. Supabase (ek dafa)
1. Supabase > SQL Editor mein `supabase-setup.sql` paste karke Run karen. Ye `admin` / `admin123` user bhi bana deta hai (login ke baad Settings mein password badal len).
2. Authentication > Providers > Email: testing ke dauran "Confirm email" band rakh sakte hain.

## 2. APK banana (GitHub khud banata hai)
1. Is poore folder ko apni nayi GitHub repository mein upload/push karen (branch: `main`).
2. Repository ke **Actions** tab mein "Build APK" chalne ka intezar karen (5–10 minute).
3. Kamyab hone par us run ke neeche **Artifacts > school-attendance-apk** se APK download karen.
4. Sab ko link dene ke liye: repository mein **Releases > Create a new release**, tag `v1.0.0` likhen. APK khud Release mein lag jayega.
5. Phone par APK kholte waqt "Install unknown apps" ki ijazat dein. Pehli dafa camera ki ijazat bhi dein.

## 3. Web version (Netlify)
Netlify mein is repository ko jorein; `netlify.toml` mein publish folder `src` pehle se set hai.
Printing aur backup download web version (Chrome) mein chalte hain, APK mein nahin.

## Kuch badalna ho
`src/index.html` mein badlav karke push karen, APK dobara ban jayegi.
