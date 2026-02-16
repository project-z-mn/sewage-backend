import { Response } from "express";
import prisma from "../prisma";
import { AuthRequest } from "../middleware/auth";

export const createOrder = async (req: AuthRequest, res: Response) => {
  const { serviceId, address, volume } = req.body;

  const order = await prisma.order.create({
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

export const getMyOrders = async (req: AuthRequest, res: Response) => {
  const orders = await prisma.order.findMany({
    where: { userId: req.user.id },
  });

  res.json(orders);
};
