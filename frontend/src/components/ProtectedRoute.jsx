import { Navigate, Outlet } from "react-router-dom";
import { isPlatformOnly } from "../lib/domain";
import { session } from "../services/apiClient";

/** Store pages: a session is required, and a shop. The platform owner has none, so /admin. */
function ProtectedRoute() {
  const token = localStorage.getItem("token");
  if (!token) {
    return <Navigate to="/login" replace />;
  }
  if (isPlatformOnly(session.user())) {
    return <Navigate to="/admin" replace />;
  }
  return <Outlet />;
}
export default ProtectedRoute;
