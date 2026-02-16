import { Router } from "express";
import prisma from "../prisma";
import { auth } from "../middleware/auth";

const router = Router();

/* ==============================
   CREATE ORDER
============================== */
router.post("/", auth, async (req: any, res) => {
  const { address, volume } = req.body;

  const order = await prisma.order.create({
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
router.get("/", auth, async (req: any, res) => {
  const orders = await prisma.order.findMany({
    where: { userId: req.user.id },
    orderBy: { createdAt: "desc" },
  });

  res.json(orders);
});

/* ==============================
   GET MY ORDERS (Alternative endpoint)
============================== */
router.get("/my-orders", auth, async (req: any, res) => {
  const orders = await prisma.order.findMany({
    where: { userId: req.user.id },
    orderBy: { createdAt: "desc" },
  });

  res.json(orders);
});

/* ==============================
   CANCEL ORDER
============================== */
router.put("/:id/cancel", auth, async (req: any, res) => {
  const id = Number(req.params.id);

  const order = await prisma.order.update({
    where: { id },
    data: { status: "CANCELED" },
  });

  res.json(order);
});

export default router;
