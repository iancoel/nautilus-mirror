function cleanupClipboardText(targetSelector) {
    const targetElement = document.querySelector(targetSelector);

    // exclude "Generic Prompt" and "Generic Output" spans, and code annotation
    // markers/tooltips, from copy
    const excludedClasses = ["gp", "go", "md-annotation"];

    // Walk the DOM recursively instead of only looking at direct children:
    // some generators (e.g. zensical) wrap each line in its own span, so the
    // "gp"/"go" spans are nested rather than being direct children of the
    // <code> element.
    function collectText(node) {
        if (
            node.nodeType === Node.ELEMENT_NODE &&
            excludedClasses.some((className) => node.classList?.contains(className))
        ) {
            return "";
        }
        if (node.nodeType === Node.TEXT_NODE) {
            return node.textContent;
        }
        return Array.from(node.childNodes || []).map(collectText).join("");
    }

    return collectText(targetElement).trim();
}

// Sets copy text to attributes lazily using an Intersection Observer.
function setCopyText() {
    // The `data-clipboard-text` attribute allows for customized content in the copy
    // See: https://www.npmjs.com/package/clipboard#copy-text-from-attribute
    const attr = "clipboardText";
    // Some generators (e.g. zensical) already pre-fill `data-clipboard-text`
    // with the raw (uncleaned) text, so we can't use that attribute's mere
    // presence as the "already patched" flag. Track patching separately.
    const patchedAttr = "clipboardPatched";
    // all "copy" buttons whose target selector is a <code> element
    const elements = document.querySelectorAll(
        'button[data-clipboard-target$="code"]',
    );
    const observer = new IntersectionObserver((entries) => {
        entries.forEach((entry) => {
            // target in the viewport that have not been patched
            if (
                entry.intersectionRatio > 0 &&
                entry.target.dataset[patchedAttr] === undefined
            ) {
                entry.target.dataset[attr] = cleanupClipboardText(
                    entry.target.dataset.clipboardTarget,
                );
                entry.target.dataset[patchedAttr] = "true";
            }
        });
    });

    elements.forEach((elt) => {
        observer.observe(elt);
    });
}

// Using the document$ observable is particularly important if you are using instant loading since
// it will not result in a page refresh in the browser
// See `How to integrate with third-party JavaScript libraries` guideline:
// https://squidfunk.github.io/mkdocs-material/customization/?h=javascript#additional-javascript
document$.subscribe(function () {
    setCopyText();
});
