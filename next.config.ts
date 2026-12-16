import { createRequire } from 'node:module';

/** @type {import('next').NextConfig} */
const nextConfig = {
  adapterPath: createRequire(import.meta.url).resolve('@stayingupwind/adapter'),
  experimental: {
    useTypeScriptCli: true,
  },
};

export default nextConfig;
