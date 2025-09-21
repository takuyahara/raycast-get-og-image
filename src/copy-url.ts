import { Clipboard, closeMainWindow, PopToRootType, showHUD, Toast } from "@raycast/api";
import isUrl from "is-url";
import { parseHTML } from "linkedom";

export default async function copyUrl(props: { arguments: Arguments.CopyUrl }) {
  let url = props.arguments.url;
  if (!url.includes("https://")) {
    url = "https://" + url;
  }

  const toast = new Toast({
    title: "Fetching og:image...",
    message: url,
    style: Toast.Style.Animated,
  });

  toast.show();

  if (!isUrl(url)) {
    toast.title = "Invalid URL";
    toast.style = Toast.Style.Failure;
    return;
  }

  try {
    const resp = await fetch(url);
    const src = await resp.text();
    const { document }: { document: Document } = parseHTML(src);
    const meta = document.querySelector<HTMLMetaElement>("meta[property='og:image']");
    if (meta === null) {
      throw new Error("og:image not found");
    }
    await Clipboard.copy(meta.content);

    toast.title = "og:image URL copied";
    toast.style = Toast.Style.Success;

    await showHUD("og:image URL copied");
    await closeMainWindow({ popToRootType: PopToRootType.Immediate });
  } catch (error) {
    toast.title = "Failed to fetch og:image";
    toast.message = (error as Error).message;
    toast.style = Toast.Style.Failure;
  }
}
