// Computes the next release (version, tag, notes) with semantic-release in dry-run mode and writes it as JSON.
// Writes an empty object when there are no releasable changes.
import { writeFile } from 'node:fs/promises';
import semanticRelease from 'semantic-release';

const [outputPath, repositoryUrl] = process.argv.slice(2);
if (!outputPath || !repositoryUrl) {
    console.error('Usage: node Get-NextRelease.mjs <outputPath> <repositoryUrl>');
    process.exit(2);
}

const result = await semanticRelease({ dryRun: true, repositoryUrl });

const release = result?.nextRelease
    ? {
          version: result.nextRelease.version,
          gitTag: result.nextRelease.gitTag,
          gitHead: result.nextRelease.gitHead,
          notes: result.nextRelease.notes,
      }
    : {};

await writeFile(outputPath, JSON.stringify(release, null, 2));
