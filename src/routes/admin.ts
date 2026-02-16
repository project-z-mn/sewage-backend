import { Router } from "express";
import prisma from "../prisma";
import { auth, adminOnly } from "../middleware/auth";

const router = Router();

/* ==============================
   GET ALL ORDERS
============================== */
router.get("/orders", auth, adminOnly, async (req, res) => {
  const orders = await prisma.order.findMany({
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
router.put("/orders/:id", auth, adminOnly, async (req, res) => {
  const id = Number(req.params.id);
  const { status } = req.body;

  const order = await prisma.order.update({
    where: { id },
    data: { status },
  });

  res.json(order);
});

/* ==============================
   DELETE ORDER
============================== */
router.delete("/orders/:id", auth, adminOnly, async (req, res) => {
  const id = Number(req.params.id);

  await prisma.order.delete({
    where: { id },
  });

  res.json({ message: "Deleted" });
});

export default router;
