module.exports = {
    branches: ['main', 'test'],
    plugins: [
        '@semantic-release/commit-analyzer',
        '@semantic-release/release-notes-generator',
        // Publish steps run in plugin order: create the GitHub release (with the VSIX) before publishing to the Marketplace.
        [
            '@semantic-release/github',
            {
                assets: [
                    {
                        path: '*.vsix',
                    },
                ],
                successComment: false,
                failComment: false,
                releasedLabels: false,
            },
        ],
        [
            'semantic-release-vsce',
            {
                packageVsix: true,
            },
        ],
    ],
};