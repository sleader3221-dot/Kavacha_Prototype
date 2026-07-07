import React, { createContext, useState, useContext, useEffect } from "react";

export interface KspUser {
  username: string;
  role: "Admin" | "Inspector" | "Sub Inspector" | "Constable";
  token: string;
  badgeNumber: string;
}

interface AuthContextType {
  user: KspUser | null;
  login: (userData: KspUser) => void;
  logout: () => void;
  hydrated: boolean;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<KspUser | null>(null);
  const [hydrated, setHydrated] = useState(false);

  useEffect(() => {
    try {
      const saved = localStorage.getItem("ksp_auth");
      if (saved) setUser(JSON.parse(saved));
    } catch {
      /* ignore */
    }
    setHydrated(true);
  }, []);

  const login = (userData: KspUser) => {
    setUser(userData);
    localStorage.setItem("ksp_auth", JSON.stringify(userData));
  };

  const logout = () => {
    setUser(null);
    localStorage.removeItem("ksp_auth");
  };

  return (
    <AuthContext.Provider value={{ user, login, logout, hydrated }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) throw new Error("useAuth must be used inside AuthProvider");
  return context;
};
