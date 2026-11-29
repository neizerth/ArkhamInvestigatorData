import { getArkhamCardsUpdates } from "@/components/meta";
import {
	APP_VERSION,
	ASSET_HOSTS,
	CACHE_DIR,
	DATA_HOSTS,
	DIST_DIR,
	MIN_CLIENT_VERSION,
	OTA_HOSTS,
} from "@/config";
import { signatures as data } from "@/data";
import assets from "@/data/assets.json";
import { createJSONReader, createJSONWriter } from "@/features";
import type { Build, BuildInfo } from "@/model";
import type { ArkhamDivider } from "arkham-divider-data";

const readCache = createJSONReader(CACHE_DIR);

export const createInvestigatorsCache = async (languages: string[] = []) => {
	console.log("creating investigators cache");

	const writeJSON = createJSONWriter(DIST_DIR);
	const arkhamCardsUpdates = getArkhamCardsUpdates();
	const icons = readCache<ArkhamDivider.Core["icons"]>("icons");
	const iconsCount = Object.keys(icons).length;

	const buildInfo: BuildInfo = {
		version: APP_VERSION,
		minClientVersion: MIN_CLIENT_VERSION,
		languages,
		iconsCount,
		arkhamCardsUpdates,
		assets,
		ota_hosts: OTA_HOSTS,
		data_hosts: DATA_HOSTS,
		asset_hosts: ASSET_HOSTS,
	};

	const build: Build = {
		...buildInfo,
		icons,
	};

	writeJSON("investigators", data);
	writeJSON("build", build);
	writeJSON("status", buildInfo);
};
