# 🚀 Хурдан эхлэх заавар (Quick Start Guide)

## Хамгийн энгийн аргаар код ажиллуулах

### 1. GitHub-с код татах

```bash
# Repository clone хийх
git clone https://github.com/project-z-mn/sewage-backend.git
cd sewage-backend

# Main branch руу шилжих (PR merge хийсний дараа)
git checkout main
git pull origin main
```

### 2. Dependencies суулгах

```bash
npm install
```

### 3. Environment variables тохируулах

`.env` файл үүсгэх:

```bash
cat > .env << 'EOF'
DATABASE_URL="postgresql://postgres:password@localhost:5432/sewage_db"
JWT_SECRET="supersecret-change-this-in-production"
PORT=4000
NODE_ENV=development
EOF
```

### 4. Database бэлтгэх

```bash
# PostgreSQL database үүсгэх
createdb sewage_db

# Эсвэл psql ашиглах:
psql -U postgres
# psql дотор:
# CREATE DATABASE sewage_db;
# \q

# Prisma schema синк хийх
npm run prisma:generate
npm run prisma:migrate

# Admin user үүсгэх
npm run seed:admin
```

### 5. Development mode-оор ажиллуулах

```bash
# Development server ажиллуулах (hot reload-тай)
npm run dev
```

Backend server ажиллаж эхэлнэ: **http://localhost:4000**

### 6. Production mode-оор ажиллуулах

```bash
# Build хийх
npm run build

# Production server ажиллуулах
npm start
```

---

## ⚡ Endpoints шалгах

### User endpoints:
- `POST /auth/register` - Шинэ хэрэглэгч бүртгэх
- `POST /auth/login` - Нэвтрэх
- `POST /orders` - Захиалга үүсгэх
- `GET /orders` - Миний захиалгууд харах
- `GET /orders/my-orders` - Миний захиалгууд харах (шинэ!)
- `PUT /orders/:id/cancel` - Захиалга цуцлах

### Admin endpoints:
- `GET /admin/orders` - Бүх захиалга харах
- `PUT /admin/orders/:id` - Захиалгын статус өөрчлөх
- `DELETE /admin/orders/:id` - Захиалга устгах

---

## 🔑 Admin нэвтрэх

```json
{
  "email": "sk21d020@student.humanities.mn",
  "password": "030521Sda$"
}
```

---

## 🐛 Алдаа гарвал

### Database холбогдохгүй байвал:
```bash
# PostgreSQL ажиллаж байгаа эсэхийг шалгах
sudo systemctl status postgresql

# Эсвэл Mac дээр:
brew services list

# PostgreSQL эхлүүлэх
sudo systemctl start postgresql
# эсвэл Mac дээр:
brew services start postgresql
```

### Port эзлэгдсэн байвал:
```bash
# 4000 порт ашиглаж байгаа process олох
lsof -i :4000

# Process зогсоох
kill -9 <PID>

# Эсвэл өөр порт ашиглах
PORT=5000 npm run dev
```

### Prisma алдаа гарвал:
```bash
# Prisma client дахин үүсгэх
npx prisma generate

# Database reset хийх (АНХААРУУЛГА: бүх өгөгдөл устана!)
npx prisma migrate reset
npm run seed:admin
```

---

## ✅ Амжилттай эсэхийг шалгах

Terminal дээр харагдах:
```
Backend running on http://localhost:4000
```

Browser дээр очиж шалгах:
```
http://localhost:4000
```

Postman эсвэл curl ашиглан endpoints шалгах:
```bash
# Login шалгах
curl -X POST http://localhost:4000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"sk21d020@student.humanities.mn","password":"030521Sda$"}'
```

---

## 📚 Дэлгэрэнгүй заавар

Deployment болон дэлгэрэнгүй заавар: `DEPLOYMENT.md` файл уншина уу.

---

**Амжилт! 🎉**
