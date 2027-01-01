// The apps read this address once a day to tell people about a new version
import latest from '../latest.js';

export const GET = () => Response.json(latest);
