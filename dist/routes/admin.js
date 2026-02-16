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
   GET ALL ORDERS
============================== */
router.get("/orders", auth_1.auth, auth_1.adminOnly, async (req, res) => {
    const orders = await prisma_1.default.order.findMany({
        include: {
            user: {
                select: {
                    email: true,
                },
            },
        },
        orderBy: { id: "desc" },
    });
    res.json(orders);
});
/* ==============================
   UPDATE STATUS
============================== */
router.put("/orders/:id", auth_1.auth, auth_1.adminOnly, async (req, res) => {
    const id = Number(req.params.id);
    const { status } = req.body;
    const order = await prisma_1.default.order.update({
        where: { id },
        data: { status },
    });
    res.json(order);
});
/* ==============================
   DELETE ORDER
============================== */
router.delete("/orders/:id", auth_1.auth, auth_1.adminOnly, async (req, res) => {
    const id = Number(req.params.id);
    await prisma_1.default.order.delete({
        where: { id },
    });
    res.json({ message: "Deleted" });
});
exports.default = router;
