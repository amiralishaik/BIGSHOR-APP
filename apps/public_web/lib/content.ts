import data from "@bigshor/content/content.json" with { type: "json" };

// The same help, guides and rules as in the app. Edit them in packages/content.
export const content = data;
export type Article = (typeof data.help)[number];

export const article = (id: string) => content.help.find((a) => a.id === id);
export const topicName = (id: string) => content.helpTopics.find((t) => t.id === id)?.name ?? "Help";
export const categoryGuide = (slug: string) => content.categoryGuides.find((g) => g.slug === slug);
export const cityGuide = (slug: string) => content.cityGuides.find((g) => g.slug === slug);
export const guide = (id: string) => content.guides.find((g) => g.id === id);
export const packingList = (slug: string) => content.packingLists.find((p) => p.slug === slug);
export const etiquette = (slug: string) => content.etiquette.find((e) => e.slug === slug)?.tip;
