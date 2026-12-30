# Publishing

For the maintainer. CI never publishes.

## Before the first release

- [ ] Make the GitHub repository public. The pub.dev page links to it, and the
      README loads its images and guides from there.
- [ ] Merge the release branch into `main`.
- [ ] Check that the name is still free: `https://pub.dev/packages/dialog_smart`
      showed no package on 30 December 2026.
- [ ] Decide which Google account, or verified publisher, will own the package.
- [ ] Have the Khmer texts reviewed by a native speaker.
- [ ] Read "Not checked" in the [validation report](validation_report.md).

## Every release

1. Set `version` in `pubspec.yaml` and in the badge of the README.
2. Describe the changes in `CHANGELOG.md`.
3. Run the checks in [Contributing](../CONTRIBUTING.md), then:

   ```bash
   flutter pub publish --dry-run
   ```

4. Commit, and wait for CI to pass.
5. Publish:

   ```bash
   flutter pub publish
   ```

6. Tag the commit with the version.

**Publishing cannot be undone.** A version can be retracted within seven days, but
it is never deleted, and its number cannot be used again.
