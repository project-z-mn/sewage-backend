# 🚀 Production Deployment Guide / Продакшн дээр ажиллуулах заавар

## Хэрхэн GitHub дээр алдаануудыг засаад код ажиллуулах вэ?

### 1️⃣ Одоогийн байдал (Current Status)

✅ **Pull Request бэлэн байна:**
- Branch: `copilot/add-user-orders-endpoint`
- Status: Pushed to GitHub
- Commits: 2 commits
- Files changed: 4 files

✅ **Шийдсэн асуудлууд:**
- Хэрэглэгчийн захиалгууд харагдахгүй байсан → Шийдэгдсэн
- Админ нэвтрэх боломжгүй байсан → Шийдэгдсэн
- Token шалгалт сул байсан → Сайжруулсан

---

## 2️⃣ GitHub дээр PR Merge хийх (Merge Pull Request)

### Алхам 1: GitHub дээр очих
```
https://github.com/project-z-mn/sewage-backend/pulls
```

### Алхам 2: Pull Request нээх
- "copilot/add-user-orders-endpoint" branch-ийн PR-г хайж олох
- PR дээр дарж нээх

### Алхам 3: Code Review хийх
- Changes tab дээр дарж өөрчлөлтүүдийг харах
- Файлууд зөв өөрчлөгдсөн эсэхийг шалгах:
  - ✓ `src/middleware/auth.ts` - JWT сайжруулсан
  - ✓ `src/routes/orders.ts` - /my-orders нэмсэн
  - ✓ `src/controllers/authController.ts` - bcryptjs засварласан
  - ✓ `.gitignore` - нэмсэн

### Алхам 4: Merge хийх
1. **"Merge pull request"** товч дарах
2. **"Confirm merge"** дарж баталгаажуулах
3. Амжилттай merge хийгдсэн эсэхийг шалгах

### Алхам 5: Branch устгах (optional)
- "Delete branch" товч дарж хуучин branch устгаж болно

---

## 3️⃣ Production Server дээр Deploy хийх

### A. Server дээр Git Pull хийх

```bash
# Server дээр холбогдох (SSH эсвэл terminal)
ssh your-server-username@your-server-ip

# Backend folder руу очих
cd /path/to/sewage-backend

# Git pull хийж шинэ код татах
git pull origin main

# Эсвэл branch merge хийсний дараа:
git fetch origin
git checkout main
git pull origin main
```

### B. Dependencies суулгах

```bash
# Node modules суулгах
npm install

# Prisma client үүсгэх
npm run prisma:generate
```

### C. Database Migration хийх

```bash
# Database schema update хийх
npm run prisma:migrate

# Admin user үүсгэх (анх удаа бол)
npm run seed:admin
```

### D. Build хийх

```bash
# TypeScript код JavaScript болгох
npm run build
```

### E. Environment Variables шалгах

`.env` файл байгаа эсэхийг шалгах:

```env
DATABASE_URL="postgresql://user:password@localhost:5432/sewage_db"
JWT_SECRET="your-super-secret-key-here"
PORT=4000
NODE_ENV=production
```

⚠️ **Анхааруулга:** Production дээр `JWT_SECRET`-ийг хүчтэй нууц үг хэрэглэх!

### F. Server ажиллуулах

#### Option 1: PM2 ашиглах (Recommended)

```bash
# PM2 суулгах (анх удаа бол)
npm install -g pm2

# Server ажиллуулах
pm2 start dist/index.js --name sewage-backend

# Status шалгах
pm2 status

# Logs харах
pm2 logs sewage-backend

# Server restart хийх
pm2 restart sewage-backend

# Server зогсоох
pm2 stop sewage-backend
```

#### Option 2: Зүгээр ажиллуулах

```bash
# Production mode-оор ажиллуулах
NODE_ENV=production node dist/index.js

# Эсвэл npm script ашиглах
npm start
```

#### Option 3: Systemd Service (Linux)

`/etc/systemd/system/sewage-backend.service` файл үүсгэх:

```ini
[Unit]
Description=Sewage Backend API
After=network.target

[Service]
Type=simple
User=your-username
WorkingDirectory=/path/to/sewage-backend
Environment=NODE_ENV=production
ExecStart=/usr/bin/node dist/index.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Ажиллуулах:
```bash
sudo systemctl daemon-reload
sudo systemctl enable sewage-backend
sudo systemctl start sewage-backend
sudo systemctl status sewage-backend
```

---

## 4️⃣ Deployment шалгах (Verify Deployment)

### Test Endpoints

#### 1. Health Check
```bash
curl http://your-server:4000/
```

#### 2. Register шалгах
```bash
curl -X POST http://your-server:4000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "testpassword123"
  }'
```

#### 3. Login шалгах
```bash
curl -X POST http://your-server:4000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "testpassword123"
  }'
```

Response-оос `token` авах:
```json
{
  "token": "eyJhbGc...",
  "role": "USER"
}
```

#### 4. Admin Login шалгах
```bash
curl -X POST http://your-server:4000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "sk21d020@student.humanities.mn",
    "password": "030521Sda$"
  }'
```

#### 5. User Orders шалгах (Token ашиглах)
```bash
# Token-ийг дээрх login-с авна
TOKEN="your-token-here"

curl -X GET http://your-server:4000/orders \
  -H "Authorization: Bearer $TOKEN"

# Эсвэл /my-orders endpoint
curl -X GET http://your-server:4000/orders/my-orders \
  -H "Authorization: Bearer $TOKEN"
```

#### 6. Admin Orders шалгах
```bash
# Admin token авах
ADMIN_TOKEN="admin-token-here"

curl -X GET http://your-server:4000/admin/orders \
  -H "Authorization: Bearer $ADMIN_TOKEN"
```

---

## 5️⃣ Алдаа засах (Troubleshooting)

### Алдаа 1: "Cannot find module"
```bash
# node_modules дахин суулгах
rm -rf node_modules package-lock.json
npm install
```

### Алдаа 2: "Database connection failed"
```bash
# Database ажиллаж байгаа эсэхийг шалгах
# PostgreSQL:
sudo systemctl status postgresql

# Database байгаа эсэхийг шалгах
psql -U postgres -c "\l"

# Database үүсгэх (хэрэв байхгүй бол)
createdb sewage_db
```

### Алдаа 3: "Port already in use"
```bash
# 4000 порт ашиглаж байгаа process олох
lsof -i :4000

# Process устгах
kill -9 <PID>
```

### Алдаа 4: "JWT Secret not found"
```bash
# .env файл байгаа эсэхийг шалгах
cat .env

# Байхгүй бол үүсгэх
echo 'JWT_SECRET="your-secret-key"' > .env
```

### Алдаа 5: "Admin cannot login"
```bash
# Admin user дахин seed хийх
npm run seed:admin

# Эсвэл psql ашиглан шалгах
psql sewage_db -c "SELECT * FROM \"User\" WHERE email='sk21d020@student.humanities.mn';"
```

---

## 6️⃣ Logs харах (View Logs)

### PM2 logs
```bash
pm2 logs sewage-backend
pm2 logs sewage-backend --lines 100
```

### Systemd logs
```bash
sudo journalctl -u sewage-backend -f
sudo journalctl -u sewage-backend --since today
```

### Manual run logs
```bash
# Redirect logs to file
node dist/index.js > app.log 2>&1 &
tail -f app.log
```

---

## 7️⃣ Rollback хийх (Rollback if needed)

Хэрэв шинэ код алдаатай бол:

```bash
# Өмнөх commit руу буцах
git log --oneline
git checkout <previous-commit-hash>
npm install
npm run build
pm2 restart sewage-backend
```

Эсвэл:

```bash
# Previous branch руу буцах
git checkout main
git reset --hard origin/main
npm install
npm run build
pm2 restart sewage-backend
```

---

## 8️⃣ Production Checklist ✅

Deployment хийхийн өмнө:

- [ ] `.env` файлд бүх зайлшгүй variables байгаа
- [ ] `JWT_SECRET` хүчтэй нууц үг
- [ ] Database ажиллаж байгаа
- [ ] Database migration хийгдсэн
- [ ] Admin user seed хийгдсэн
- [ ] `npm run build` амжилттай
- [ ] Port сул байгаа (4000)
- [ ] Firewall port нээлттэй (хэрэв шаардлагатай бол)
- [ ] Logs харах боломжтой
- [ ] Backup хийгдсэн

Deployment хийсний дараа:

- [ ] Server ажиллаж байгаа
- [ ] `/auth/login` endpoint ажиллаж байгаа
- [ ] `/orders` endpoint ажиллаж байгаа
- [ ] `/admin/orders` endpoint ажиллаж байгаа
- [ ] Admin нэвтэрч чадаж байгаа
- [ ] User захиалга үүсгэж чадаж байгаа
- [ ] Frontend холбогдож чадаж байгаа

---

## 9️⃣ Дараагийн алхамууд (Next Steps)

1. **Monitor production**
   - PM2 monitoring хэрэглэх: `pm2 monit`
   - Error logs харах

2. **Setup CI/CD** (optional)
   - GitHub Actions ашиглах автомат deployment хийхэд
   
3. **Backup strategy**
   - Database backup үе үе хийх
   - Code backup хийх

4. **Security improvements**
   - HTTPS setup хийх
   - Rate limiting нэмэх
   - Environment variables сайн удирдах

---

## 🆘 Тусламж хэрэгтэй бол

Асуудал гарвал:
1. Error logs шалгах
2. Database холболт шалгах
3. Environment variables шалгах
4. Port сул эсэхийг шалгах
5. npm packages зөв суусан эсэхийг шалгах

---

## 📞 Холбоо барих

GitHub Issues: https://github.com/project-z-mn/sewage-backend/issues

---

**Амжилт хүсье! 🎉**
