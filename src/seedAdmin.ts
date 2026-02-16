import prisma from "./prisma";
import bcrypt from "bcryptjs";

async function main() {
  const email = "sk21d020@student.humanities.mn";
  const password = await bcrypt.hash("030521Sda$", 10);

  await prisma.user.upsert({
    where: { email },
    update: { password, role: "ADMIN" },
    create: { email, password, role: "ADMIN" }
  });

  console.log("Admin ready");
}

main();
