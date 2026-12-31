// Clipboard helper for mist_ptfx_placer
// Receives { string: "..." } via NUI message and copies to clipboard.

const copyToClipboard = (str) => {
    const el = document.createElement('textarea');
    el.value = str;
    document.body.appendChild(el);
    el.select();
    document.execCommand('copy');
    document.body.removeChild(el);
};

window.addEventListener('message', (event) => {
    if (event.data && event.data.string) {
        copyToClipboard(event.data.string);
    }
});
