#!/usr/bin/env node
// Compiles .loom SFCs, builds dist/board.mjs (--target js-none), and stages dist/lin-web.mjs for static hosting.

import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');

function resolveLinBin() {
	if (process.env.LIN_BIN) return process.env.LIN_BIN;
	const ext = process.platform === 'win32' ? '.exe' : '';
	const linHome = process.env.LIN_HOME || path.join(os.homedir(), '.lin');
	const defaultFile = path.join(linHome, 'default_toolchain');
	if (fs.existsSync(defaultFile)) {
		const ver = fs.readFileSync(defaultFile, 'utf8').trim();
		if (ver) {
			const tcBin = path.join(linHome, 'toolchains', ver, 'bin', `lin${ext}`);
			if (fs.existsSync(tcBin)) return tcBin;
		}
	}
	const shimBin = path.join(linHome, 'bin', `lin${ext}`);
	if (fs.existsSync(shimBin)) return shimBin;
	return `lin${ext}`;
}

const linBin = resolveLinBin();

function runLin(args) {
	execFileSync(linBin, args, { cwd: rootDir, stdio: 'inherit' });
}

// 1. Ensure dependencies (.lin/deps/loom & .lin/deps/web) are fetched
if (!fs.existsSync(path.join(rootDir, '.lin', 'deps', 'loom', 'scripts', 'loomc.mjs'))) {
	try {
		runLin(['check']);
	} catch {
		// Expected before .loom SFCs are compiled on a clean checkout
	}
}

// 2. Compile all .loom SFC files in src/
const loomcPath = path.join(rootDir, '.lin', 'deps', 'loom', 'scripts', 'loomc.mjs');
const { compileDirectory } = await import(pathToFileURL(loomcPath).href);
const compiled = compileDirectory(path.join(rootDir, 'src'));
for (const item of compiled) {
	console.log(`[loomc] ${path.relative(rootDir, item.input)} -> ${path.relative(rootDir, item.output)} (${item.componentName})`);
}

// 3. Build js-none bundle with source map
fs.mkdirSync(path.join(rootDir, 'dist'), { recursive: true });
runLin(['build', '--target', 'js-none', '--sourcemap', '-o', 'dist/board.mjs']);

// 4. Copy web bridge next to dist/board.mjs for zero-config static hosting / GitHub Pages
const bridgeSrc = path.join(rootDir, '.lin', 'deps', 'web', 'bridge', 'lin-web.mjs');
const bridgeDst = path.join(rootDir, 'dist', 'lin-web.mjs');
fs.copyFileSync(bridgeSrc, bridgeDst);
console.log(`[build] staged ${path.relative(rootDir, bridgeDst)}`);
