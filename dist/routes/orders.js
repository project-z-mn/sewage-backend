"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const prisma_1 = __importDefault(require("../prisma"));
const auth_1 = require("../middleware/auth");
const router = (0, express_1.Router)();
/* ==============================
   CREATE ORDER
============================== */
router.post("/", auth_1.auth, async (req, res) => {
    const { address, volume } = req.body;
    const order = await prisma_1.default.order.create({
        data: {
            address,
            volume: Number(volume),
            userId: req.user.id,
        },
    });
    res.json(order);
});
/* ==============================
   GET MY ORDERS
============================== */
router.get("/", auth_1.auth, async (req, res) => {
    const orders = await prisma_1.default.order.findMany({
        where: { userId: req.user.id },
        orderBy: { createdAt: "desc" },
    });
    res.json(orders);
});
/* ==============================
   GET MY ORDERS (Alternative endpoint)
============================== */
router.get("/my-orders", auth_1.auth, async (req, res) => {
    const orders = await prisma_1.default.order.findMany({
        where: { userId: req.user.id },
        orderBy: { createdAt: "desc" },
    });
    res.json(orders);
});
/* ==============================
   CANCEL ORDER
============================== */
router.put("/:id/cancel", auth_1.auth, async (req, res) => {
    const id = Number(req.params.id);
    const order = await prisma_1.default.order.update({
        where: { id },
        data: { status: "CANCELED" },
    });
    res.json(order);
});
exports.default = router;
