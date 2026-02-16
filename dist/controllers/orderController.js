"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getMyOrders = exports.createOrder = void 0;
const prisma_1 = __importDefault(require("../prisma"));
const createOrder = async (req, res) => {
    const { serviceId, address, volume } = req.body;
    const order = await prisma_1.default.order.create({
        data: {
            status: "PENDING",
            userId: req.user.id,
            address,
            volume,
            user: {
                connect: {
                    id: req.user.id,
                },
            },
        },
    });
    res.json(order);
};
exports.createOrder = createOrder;
const getMyOrders = async (req, res) => {
    const orders = await prisma_1.default.order.findMany({
        where: { userId: req.user.id },
    });
    res.json(orders);
};
exports.getMyOrders = getMyOrders;
