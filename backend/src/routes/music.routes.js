
import express from "express";

import {
    searchMusic,
    getTrendingMusic,
    getPopularPicksMusic,
    getPopularArtistsMusic,
    getMusicById,
    getMoodMusic
} from "../controllers/music.controller.js";

const router = express.Router();

// Search tracks.
router.get("/search", searchMusic);

// Existing Trending tracks.
router.get("/trending", getTrendingMusic);

// NEW: Popular Picks.
router.get("/popular", getPopularPicksMusic);

// NEW: Popular Artists.
router.get("/popular-artists", getPopularArtistsMusic);

// Tracks by mood.
router.get("/mood/:mood", getMoodMusic);

// Track details. Keep this route last.
router.get("/:id", getMusicById);

export default router;
