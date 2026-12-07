# Preloved Hub

🛍️ **E-commerce marketplace untuk barang preloved** dengan Flutter frontend dan Node.js backend.

## 🚀 Features

### Customer
- ✅ Browse produk preloved
- ✅ Search & filter by category
- ✅ View product details
- ✅ Place orders
- ✅ View order history
- ✅ User profile management

### Admin
- ✅ Professional dashboard with statistics
- ✅ Product management (CRUD)
- ✅ Order management
- ✅ Image upload (Cloudinary)
- ✅ Real-time revenue tracking
- ✅ Low stock alerts

## 🛠️ Tech Stack

### Frontend
- **Flutter** - Cross-platform UI framework
- **Dart** - Programming language
- **HTTP** - API communication
- **Cached Network Image** - Image caching

### Backend
- **Node.js** - Runtime environment
- **Express.js** - Web framework
- **MySQL (Aiven)** - Cloud database
- **JWT** - Authentication
- **Cloudinary** - Image hosting
- **Bcrypt** - Password hashing

## 🎨 Design System

- **Color Scheme**: Navy Blue (#1E3A5F) & Charcoal (#2C3E50)
- **Typography**: Inter font family with proper hierarchy
- **Layout**: Responsive 2-column grid
- **Components**: Modern, reusable components
- **UI/UX**: Professional marketplace design

## 📦 Installation

### Backend Setup

```bash
cd backend
npm install
```

Create `.env` file:
```env
PORT=3000
DB_HOST=your-aiven-host
DB_PORT=25823
DB_USER=avnadmin
DB_PASSWORD=your-password
DB_NAME=preloved_hub
DB_SSL=true
JWT_SECRET=your-secret-key
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret
```

Setup database:
```bash
node src/migrations/setup_aiven_db.js
```

Run backend:
```bash
npm run dev
```

### Frontend Setup

```bash
cd frontend_preloved
flutter pub get
flutter run -d chrome
```

## 🔑 Default Credentials

**Admin:**
- Email: admin@test.com
- Password: admin123

**Customer:**
- Email: customer@test.com
- Password: customer123

## 📱 Screenshots

(Add screenshots here)

## 🚀 Deployment

### Backend (Vercel)
1. Push to GitHub
2. Connect repository to Vercel
3. Add environment variables
4. Deploy

### Frontend
- Web: Vercel/Netlify
- Mobile: Build APK/IPA

## 📄 API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user

### Products
- `GET /api/products` - Get all products
- `GET /api/products/:id` - Get product by ID
- `POST /api/products` - Create product (admin)
- `PUT /api/products/:id` - Update product (admin)
- `DELETE /api/products/:id` - Delete product (admin)

### Orders
- `GET /api/orders` - Get all orders (admin)
- `GET /api/orders/user/:userId` - Get user orders
- `POST /api/orders` - Create order
- `PATCH /api/orders/:id/status` - Update order status (admin)

### Upload
- `POST /api/upload` - Upload image to Cloudinary

## 👨‍💻 Developer

Created by **Bintang** for SMK RPL Project

## 📝 License

MIT License
