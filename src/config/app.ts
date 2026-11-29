import fs from "node:fs";
import path from "node:path";
import { parse as parseEnv } from "dotenv";
import pkg from "../../package.json";

export const ROOT_DIR = path.join(__dirname, "/../..");

export const DIST_DIR = path.join(ROOT_DIR, "dist");
export const CACHE_DIR = path.join(ROOT_DIR, "cache");

export const DOWNLOADS_DIR = path.join(CACHE_DIR, "downloads");
export const CACHED_IMAGES_DIR = path.join(CACHE_DIR, "images");

export const DEVELOPMENT_MODE = process.env.NODE_ENV === "development";
export const APP_VERSION = pkg.version;

export const MIN_CLIENT_VERSION = "2.0.0";

export const IMAGES_ASSETS_URL = process.env.IMAGES_ASSETS_URL;

const parseHosts = (value = "") =>
	value
		.split(",")
		.map((host) => host.trim())
		.filter(Boolean);

const readEnvFile = (filename: string) => {
	const filepath = path.join(ROOT_DIR, filename);
	if (!fs.existsSync(filepath)) {
		return {};
	}
	return parseEnv(fs.readFileSync(filepath));
};

const localEnv = readEnvFile(".env.local");
const baseEnv = readEnvFile(".env");

/** Non-empty .env.local overrides .env; otherwise fall back to .env. */
const resolveHosts = (key: "OTA_HOSTS" | "DATA_HOSTS" | "ASSET_HOSTS") => {
	const localHosts = parseHosts(localEnv[key]);
	return localHosts.length > 0 ? localHosts : parseHosts(baseEnv[key]);
};

export const OTA_HOSTS = resolveHosts("OTA_HOSTS");
export const DATA_HOSTS = resolveHosts("DATA_HOSTS");
export const ASSET_HOSTS = resolveHosts("ASSET_HOSTS");
