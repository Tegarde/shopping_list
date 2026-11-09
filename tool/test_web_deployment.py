"""Safety checks for the web release configuration (no external services)."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]

class WebDeploymentTests(unittest.TestCase):
    def test_ci_uses_the_committed_dependency_lockfile(self):
        import subprocess
        tracked = subprocess.run(
            ['git', 'ls-files', '--error-unmatch', 'pubspec.lock'],
            cwd=ROOT, capture_output=True, text=True,
        )
        self.assertEqual(tracked.returncode, 0, 'Commit the app lockfile so CI uses the tested package versions.')
        workflow = (ROOT / '.github/workflows/main.yml').read_text(encoding='utf-8')
        dependency_steps = [line.strip() for line in workflow.splitlines() if 'run: flutter pub get' in line]
        self.assertTrue(dependency_steps)
        self.assertTrue(all('--enforce-lockfile' in step for step in dependency_steps))

    def test_web_job_uses_oidc_without_embedding_groq_key(self):
        workflow = (ROOT / '.github/workflows/main.yml').read_text(encoding='utf-8')
        match = re.search(r'^  deploy_web:\n(.*?)(?=^  [A-Za-z_][\w-]*:|\Z)', workflow, re.M | re.S)
        self.assertIsNotNone(match, 'A separate deploy_web job is required')
        job = match.group(1)
        self.assertIn('needs: [verify, verify_rules]', job)
        self.assertIn("github.ref == 'refs/heads/main'", job)
        self.assertIn("github.event_name == 'push'", job)
        self.assertIn('id-token: write', job)
        self.assertIn('contents: read', job)
        self.assertIn('google-github-actions/auth@', job)
        self.assertIn('workload_identity_provider:', job)
        self.assertIn('service_account:', job)
        verify_job = re.search(r'^  verify:\n(.*?)(?=^  [A-Za-z_][\w-]*:|\Z)', workflow, re.M | re.S).group(1)
        web_build = next(line for line in verify_job.splitlines() if 'flutter build web' in line)
        self.assertIn('flutter build web --release --no-tree-shake-icons', web_build)
        self.assertNotIn('--dart-define', web_build)
        self.assertNotIn('GROQ_API_KEY', web_build)
        self.assertIn('actions/download-artifact@', job)
        self.assertIn('--only firestore:rules,hosting', job)
        self.assertNotIn('GROQ_API_KEY', job)
        self.assertNotIn('--dart-define', job)
        self.assertNotIn('credentials_json:', job)

if __name__ == '__main__':
    unittest.main()
