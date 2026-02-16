/*
  Warnings:

  - You are about to drop the column `lat` on the `Order` table. All the data in the column will be lost.
  - You are about to drop the column `lng` on the `Order` table. All the data in the column will be lost.
  - You are about to drop the column `resetToken` on the `User` table. All the data in the column will be lost.
  - You are about to drop the column `resetTokenExpiry` on the `User` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "Order" DROP COLUMN "lat",
DROP COLUMN "lng";

-- AlterTable
ALTER TABLE "User" DROP COLUMN "resetToken",
DROP COLUMN "resetTokenExpiry";
