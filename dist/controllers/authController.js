"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.login = exports.register = void 0;
const prisma_1 = __importDefault(require("../prisma"));
const bcrypt_1 = __importDefault(require("bcrypt"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
// REGISTER
const register = async (req, res) => {
    const { email, password } = req.body;
    const existing = await prisma_1.default.user.findUnique({
        where: { email },
    });
    if (existing) {
        return res.status(400).json({ message: "Email бүртгэлтэй байна" });
    }
    const hashed = await bcrypt_1.default.hash(password, 10);
    const user = await prisma_1.default.user.create({
        data: {
            email,
            password: hashed,
            role: "USER",
        },
    });
    res.json(user);
};
exports.register = register;
// LOGIN
const login = async (req, res) => {
    const { email, password } = req.body;
    const user = await prisma_1.default.user.findUnique({
        where: { email },
    });
    if (!user) {
        return res.status(400).json({ message: "Имэйл эсвэл нууц үг буруу" });
    }
    const valid = await bcrypt_1.default.compare(password, user.password);
    if (!valid) {
        return res.status(400).json({ message: "Имэйл эсвэл нууц үг буруу" });
    }
    const token = jsonwebtoken_1.default.sign({ id: user.id, role: user.role }, process.env.JWT_SECRET, { expiresIn: "1d" });
    res.json({ token, role: user.role });
};
exports.login = login;
