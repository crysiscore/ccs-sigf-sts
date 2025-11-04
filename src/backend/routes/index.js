import express from "express";
import authRoutes from "./auth.js";
import authenticate from "../middleware/authenticate.js";
import workerRoutes from "./workers.js";
import sectorRoutes from "./sectors.js";
import vacationRoutes from "./vacations.js";
import userRoutes from "./users.js";
import reportRoutes from "./reports.js";
import notificationRoutes from "./notifications.js";
import auditRoutes from "./audit.js";
import settingsRoutes from "./settings.js";
import locationRoutes from "./locations.js";
import holidayRoutes from "./holidays.js";

const router = express.Router();

router.use("/auth", authRoutes);
router.use(authenticate);
router.use("/workers", workerRoutes);
router.use("/sectors", sectorRoutes);
router.use("/vacations", vacationRoutes);
router.use("/users", userRoutes);
router.use("/reports", reportRoutes);
router.use("/notifications", notificationRoutes);
router.use("/audit", auditRoutes);
router.use("/settings", settingsRoutes);
router.use("/locations", locationRoutes);
router.use("/holidays", holidayRoutes);

export default router;
