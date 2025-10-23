import React from "react";
import ReactDOM from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import { PublicClientApplication } from "@azure/msal-browser";
import { MsalProvider } from "@azure/msal-react";
import "./index.css";
import App from "./App";
import { msalConfig } from "./auth/msalConfig";
import { AuthProvider } from "./context/AuthContext.jsx";

const msalInstance = new PublicClientApplication(msalConfig);

const root = ReactDOM.createRoot(document.getElementById("root"));

msalInstance
  .initialize()
  .then(() =>
    msalInstance.handleRedirectPromise().then((result) => {
      if (result) {
        msalInstance.setActiveAccount(result.account);
      }
    })
  )
  .catch((error) => {
    console.error("Erro no fluxo de redirecionamento MSAL", error);
  })
  .finally(() => {
    root.render(
      <React.StrictMode>
        <MsalProvider instance={msalInstance}>
          <AuthProvider>
            <BrowserRouter>
              <App />
            </BrowserRouter>
          </AuthProvider>
        </MsalProvider>
      </React.StrictMode>
    );
  });
