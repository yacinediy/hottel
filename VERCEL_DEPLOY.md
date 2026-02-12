# 🚀 دليل نشر منصة Rayhine على Vercel

بما أن Vercel مصمم للأطر البرمجية مثل React/Next.js، فإن نشر Flutter يتطلب خطوة بناء بسيطة. إليك الطريقتين:

## ⚡ الطريقة الأولى: الرفع المباشر (الأسرع)

1. **قم ببناء المشروع محلياً:**
   ```bash
   flutter build web --release --web-renderer canvaskit
   ```

2. **ادخل إلى مجلد الويب الناتج:**
   ```bash
   cd build/web
   ```

3. **ارفع إلى Vercel:**
   (تأكد من وجود Vercel CLI مثبت لديك `npm install -g vercel`)
   ```bash
   vercel --prod
   ```

---

## 🤖 الطريقة الثانية: عبر GitHub (تحديث تلقائي)

إذا أردت أن يتم التحديث تلقائياً بمجرد رفع الكود إلى GitHub، يمكنك استخدام **GitHub Actions**.

1. في مشروعك، أنشئ مجلد `.github/workflows`.
2. أنشئ بداخله ملف اسمه `deploy-vercel.yml`.
3. استخدم الإعداد التالي:

```yaml
name: Deploy to Vercel
on:
  push:
    branches: [ main ] # أو اسم الفرع الرئيسي لديك

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
      - run: flutter build web --release --web-renderer canvaskit
      - uses: amondnet/vercel-action@v20
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
          working-directory: ./build/web
          vercel-args: '--prod'
```

---

## 📝 ملاحظات هامة لـ Vercel:
- **Routing:** ملف `vercel.json` الذي أنشأته لك يتعامل مع التنقل الداخلي (مثلاً لو دخل المستخدم لرابط `/admin` مباشرة سيعمل الرابط دون مشاكل).
- **SEO:** تأكد من تحديث `web/index.html` بالكلمات المفتاحية التي تريدها ليظهر موقعك في نتائج البحث.
- **Image Cache:** تم ضبط الإعدادات لتسريع تحميل الصور والأصول (Assets) عبر Verel Edge Network.

---
**جاهز للانطلاق!** جرب الطريقة الأولى الآن وستجد موقعك يعمل على رابط مثل `rayhine-hotel.vercel.app`.
