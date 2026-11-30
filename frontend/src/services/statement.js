import { apiGet } from "./apiClient";

/**
 * GET /public/statements/{token}: a customer's debt statement from the shop's WhatsApp link.
 * No sign-in; a wrong, stopped or renewed link answers 404 STATEMENT_LINK_INVALID.
 */
export async function getPublicStatement(token) {
  const result = await apiGet(`/public/statements/${encodeURIComponent(token)}`);
  return result.data;
}
