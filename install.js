#!/usr/bin/env node
const { execFile } = require("child_process");
const { writeFileSync, mkdtempSync } = require("fs");
const { tmpdir } = require("os");
const { join } = require("path");
const pkg = require("./package.json");

const releaseUrl = `https://github.com/SSBun/Shark/releases/download/v${pkg.version}`;
const dmgUrl = `${releaseUrl}/Shark-${pkg.version}.dmg`;
const dmgPath = join(
  mkdtempSync(join(tmpdir(), "Shark-")),
  `Shark-${pkg.version}.dmg`
);

async function install() {
  console.log(`Downloading Shark ${pkg.version}...`);
  let response = await fetch(dmgUrl);
  // Existing releases retain their original archive names.
  if (response.status === 404) {
    response = await fetch(`${releaseUrl}/SharkSpace-${pkg.version}.dmg`);
  }

  if (!response.ok) {
    throw new Error(`Download failed: ${response.status} ${response.url || dmgUrl}`);
  }

  writeFileSync(dmgPath, Buffer.from(await response.arrayBuffer()));
  console.log("Opening Shark DMG...");
  console.log("Drag Shark to Applications to install.\n");

  execFile("open", [dmgPath], (err) => {
    if (err) {
      console.error("Failed to open DMG:", err.message);
      process.exitCode = 1;
    }
  });
}

install().catch((err) => {
  console.error(err.message);
  process.exit(1);
});
