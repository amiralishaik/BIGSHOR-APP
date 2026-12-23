import type { MetadataRoute } from "next";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "BIGSHOR", short_name: "BIGSHOR", description: "Find events, book tickets and meet people.", lang: "en-IN", start_url: "/", display: "standalone",
    background_color: "#FFFFFF", theme_color: "#3B2FD9", icons: [{ src: "/icon.svg", sizes: "any", type: "image/svg+xml" }],
    shortcuts: [{ name: "Help", url: "/help" }, { name: "Host events", url: "/organizers" }],
  };
}
