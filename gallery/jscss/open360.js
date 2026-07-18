"use strict";

const MANIFEST_URL = "gallery.json";

const state = {
  allItems: [],
  visibleItems: [],
  currentIndex: -1,
  viewer: null
};

const elements = {
  gallery: document.getElementById("gallery"),
  summary: document.getElementById("gallerySummary"),
  search: document.getElementById("searchInput"),
  overlay: document.getElementById("viewerOverlay"),
  viewerTitle: document.getElementById("viewerTitle"),
  viewerMeta: document.getElementById("viewerMeta"),
  previous: document.getElementById("previousButton"),
  next: document.getElementById("nextButton"),
  close: document.getElementById("closeButton")
};

function normaliseDate(value) {
  if (!value) {
    return null;
  }

  return value.replace(
    /([+-]\d{2})(\d{2})$/,
    "$1:$2"
  );
}

function parseDate(value) {
  const normalised = normaliseDate(value);

  if (!normalised) {
    return null;
  }

  const date = new Date(normalised);

  if (Number.isNaN(date.getTime())) {
    return null;
  }

  return date;
}

function formatGroupDate(dateText) {
  const date = parseDate(`${dateText}T12:00:00`);

  if (!date) {
    return dateText || "Unknown date";
  }

  return new Intl.DateTimeFormat(
    undefined,
    {
      weekday: "long",
      year: "numeric",
      month: "long",
      day: "numeric"
    }
  ).format(date);
}

function formatCaptureTime(value) {
  const date = parseDate(value);

  if (!date) {
    return "Capture time unavailable";
  }

  return new Intl.DateTimeFormat(
    undefined,
    {
      hour: "2-digit",
      minute: "2-digit"
    }
  ).format(date);
}

function formatViewerDate(value) {
  const date = parseDate(value);

  if (!date) {
    return "Capture date unavailable";
  }

  return new Intl.DateTimeFormat(
    undefined,
    {
      dateStyle: "long",
      timeStyle: "short"
    }
  ).format(date);
}

function formatFileSize(bytes) {
  if (
    typeof bytes !== "number" ||
    !Number.isFinite(bytes)
  ) {
    return "";
  }

  const units = ["B", "KB", "MB", "GB"];
  let size = bytes;
  let unitIndex = 0;

  while (size >= 1024 && unitIndex < units.length - 1) {
    size /= 1024;
    unitIndex += 1;
  }

  const precision = unitIndex === 0 ? 0 : 1;

  return `${size.toFixed(precision)} ${units[unitIndex]}`;
}

function friendlyName(filename) {
  return filename
    .replace(/_pano\.(jpe?g|png)$/i, "")
    .replaceAll("_", " ");
}

function groupItemsByDate(items) {
  const groups = new Map();

  for (const item of items) {
    const date = item.date || "Unknown date";

    if (!groups.has(date)) {
      groups.set(date, []);
    }

    groups.get(date).push(item);
  }

  return groups;
}

function createCard(item) {
  const button = document.createElement("button");
  button.className = "panorama-card";
  button.type = "button";
  button.dataset.id = item.id;
  button.setAttribute(
    "aria-label",
    `Open panorama ${item.filename}`
  );

  const thumbnailWrap = document.createElement("div");
  thumbnailWrap.className = "thumbnail-wrap";

  const image = document.createElement("img");
  image.src = item.thumbnail;
  image.alt = "";
  image.loading = "lazy";
  image.decoding = "async";

  const badge = document.createElement("span");
  badge.className = "view-badge";
  badge.textContent = "View 360°";

  thumbnailWrap.append(image, badge);

  const info = document.createElement("div");
  info.className = "card-info";

  const title = document.createElement("p");
  title.className = "card-title";
  title.textContent = friendlyName(item.filename);
  title.title = item.filename;

  const metadata = document.createElement("div");
  metadata.className = "card-meta";

  const time = document.createElement("span");
  time.textContent = formatCaptureTime(item.captured);

  const size = document.createElement("span");
  size.textContent = formatFileSize(item.sizeBytes);

  metadata.append(time, size);
  info.append(title, metadata);
  button.append(thumbnailWrap, info);

  return button;
}

function renderGallery(items) {
  state.visibleItems = items;
  elements.gallery.replaceChildren();

  const total = state.allItems.length;
  const shown = items.length;

  elements.summary.textContent =
    shown === total
      ? `${total} panorama${total === 1 ? "" : "s"}`
      : `${shown} of ${total} panoramas`;

  if (items.length === 0) {
    const empty = document.createElement("div");
    empty.className = "empty-state";
    empty.textContent =
      total === 0
        ? "No panoramas have been generated yet."
        : "No panoramas match your search.";

    elements.gallery.appendChild(empty);
    return;
  }

  const fragment = document.createDocumentFragment();
  const groups = groupItemsByDate(items);

  for (const [date, groupItems] of groups) {
    const section = document.createElement("section");
    section.className = "date-group";

    const heading = document.createElement("div");
    heading.className = "date-heading";

    const title = document.createElement("h3");
    title.textContent = formatGroupDate(date);

    const count = document.createElement("span");
    count.className = "date-count";
    count.textContent =
      `${groupItems.length} ` +
      `photo${groupItems.length === 1 ? "" : "s"}`;

    heading.append(title, count);

    const grid = document.createElement("div");
    grid.className = "thumbnail-grid";

    for (const item of groupItems) {
      grid.appendChild(createCard(item));
    }

    section.append(heading, grid);
    fragment.appendChild(section);
  }

  elements.gallery.appendChild(fragment);
}

function destroyViewer() {
  if (
    state.viewer &&
    typeof state.viewer.destroy === "function"
  ) {
    state.viewer.destroy();
  }

  state.viewer = null;

  const viewerRoot = document.getElementById(
    "panoramaViewer"
  );

  if (viewerRoot) {
    viewerRoot.replaceChildren();
  }
}

function updateNavigationButtons() {
  elements.previous.disabled =
    state.currentIndex <= 0;

  elements.next.disabled =
    state.currentIndex < 0 ||
    state.currentIndex >= state.visibleItems.length - 1;
}

function openPanoramaByIndex(index) {
  if (
    index < 0 ||
    index >= state.visibleItems.length
  ) {
    return;
  }

  const item = state.visibleItems[index];

  state.currentIndex = index;

  destroyViewer();

  elements.viewerTitle.textContent =
    friendlyName(item.filename);

  const dimensions =
    item.width && item.height
      ? `${item.width} × ${item.height}`
      : "";

  elements.viewerMeta.textContent = [
    formatViewerDate(item.captured),
    dimensions,
    formatFileSize(item.sizeBytes)
  ]
    .filter(Boolean)
    .join(" · ");

  elements.overlay.hidden = false;
  document.body.classList.add("viewer-open");

  state.viewer = pannellum.viewer(
    "panoramaViewer",
    {
      type: "equirectangular",
      panorama: item.url,
      autoLoad: true,
      showControls: true,
      compass: false,
      hfov: 100
    }
  );

  updateNavigationButtons();

  const hash = new URLSearchParams();
  hash.set("pano", item.id);

  history.replaceState(
    null,
    "",
    `#${hash.toString()}`
  );

  elements.close.focus();
}

function closePanorama() {
  if (elements.overlay.hidden) {
    return;
  }

  destroyViewer();

  elements.overlay.hidden = true;
  document.body.classList.remove("viewer-open");
  state.currentIndex = -1;

  history.replaceState(
    null,
    "",
    `${location.pathname}${location.search}`
  );
}

function showPrevious() {
  openPanoramaByIndex(state.currentIndex - 1);
}

function showNext() {
  openPanoramaByIndex(state.currentIndex + 1);
}

function openFromHash() {
  const hash = location.hash.startsWith("#")
    ? location.hash.slice(1)
    : location.hash;

  const parameters = new URLSearchParams(hash);
  const wantedId = parameters.get("pano");

  if (!wantedId) {
    return;
  }

  const index = state.visibleItems.findIndex(
    item => item.id === wantedId
  );

  if (index >= 0) {
    openPanoramaByIndex(index);
  }
}

function filterGallery() {
  const query = elements.search.value
    .trim()
    .toLocaleLowerCase();

  if (!query) {
    renderGallery(state.allItems);
    return;
  }

  const filtered = state.allItems.filter(item => {
    const searchable = [
      item.filename,
      item.date,
      item.captured
    ]
      .filter(Boolean)
      .join(" ")
      .toLocaleLowerCase();

    return searchable.includes(query);
  });

  renderGallery(filtered);
}

async function loadManifest() {
  try {
    const response = await fetch(
      MANIFEST_URL,
      {
        cache: "no-store"
      }
    );

    if (!response.ok) {
      throw new Error(
        `HTTP ${response.status}`
      );
    }

    const manifest = await response.json();

    if (!Array.isArray(manifest.panoramas)) {
      throw new Error(
        "Manifest does not contain a panoramas array"
      );
    }

    state.allItems = manifest.panoramas;
    renderGallery(state.allItems);
    openFromHash();
  } catch (error) {
    console.error(error);

    elements.summary.textContent =
      "Gallery unavailable";

    const message = document.createElement("div");
    message.className = "error-state";
    message.textContent =
      "Open360 could not load gallery.json. " +
      "Run open360-gallery and reload the page.";

    elements.gallery.replaceChildren(message);
  }
}

elements.gallery.addEventListener(
  "click",
  event => {
    const card = event.target.closest(
      ".panorama-card"
    );

    if (!card) {
      return;
    }

    const index = state.visibleItems.findIndex(
      item => item.id === card.dataset.id
    );

    openPanoramaByIndex(index);
  }
);

elements.search.addEventListener(
  "input",
  filterGallery
);

elements.previous.addEventListener(
  "click",
  showPrevious
);

elements.next.addEventListener(
  "click",
  showNext
);

elements.close.addEventListener(
  "click",
  closePanorama
);

document.addEventListener(
  "keydown",
  event => {
    if (elements.overlay.hidden) {
      return;
    }

    if (event.key === "Escape") {
      closePanorama();
      return;
    }

    if (event.key === "ArrowLeft") {
      showPrevious();
      return;
    }

    if (event.key === "ArrowRight") {
      showNext();
    }
  }
);

loadManifest();
