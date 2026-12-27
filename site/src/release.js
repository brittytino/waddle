const REPO = 'brittytino/waddle';

/** Point every download button at the newest APK. Without a reply they keep linking to the releases page. */
export async function linkLatestRelease() {
  try {
    const res = await fetch(`https://api.github.com/repos/${REPO}/releases/latest`);
    if (!res.ok) return;
    const release = await res.json();
    const apk = release.assets?.find((a) => a.name.endsWith('.apk'));
    if (!apk?.browser_download_url?.startsWith(`https://github.com/${REPO}/`)) return;
    document.querySelectorAll('[data-apk]').forEach((a) => (a.href = apk.browser_download_url));
    const date = new Date(release.published_at).toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric' });
    const all = document.querySelector('#release a');
    document.getElementById('release').replaceChildren(`${release.tag_name}, ${Math.round(apk.size / 1e6)} MB, ${date}. See `, all, '.');
  } catch { /* offline or rate limited: the static links still work */ }
}
