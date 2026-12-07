module.exports = {
    branches: ['main', 'test'],
    plugins: [
        '@semantic-release/commit-analyzer',
        '@semantic-release/release-notes-generator',
        [
            'semantic-release-vsce',
            {
                packageVsix: true,
            },
        ],
        // GitHub releases are created by .github/workflows/release.yml when the release tag is pushed.
    ],
};
