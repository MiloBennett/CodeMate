import { preferences } from '@kit.ArkData';
import { CodeSnippet } from '../models/Types';

const STORAGE_NAME = 'CodeMatePrefs';
const SNIPPETS_KEY = 'saved_snippets';

export class CodeStorage {
  private static instance: CodeStorage;
  private pref: preferences.Preferences | null = null;

  static getInstance(): CodeStorage {
    if (!CodeStorage.instance) {
      CodeStorage.instance = new CodeStorage();
    }
    return CodeStorage.instance;
  }

  async init(context: Context) {
    this.pref = await preferences.getPreferences(context, STORAGE_NAME);
  }

  async getAllSnippets(): Promise<CodeSnippet[]> {
    const jsonStr = await this.pref?.get(SNIPPETS_KEY, '[]');
    return JSON.parse(String(jsonStr));
  }

  async saveSnippet(snippet: CodeSnippet): Promise<void> {
    const snippets = await this.getAllSnippets();
    const existingIndex = snippets.findIndex(s => s.id === snippet.id);
    if (existingIndex >= 0) {
      snippets[existingIndex] = snippet;
    } else {
      snippets.unshift(snippet);
    }
    await this.pref?.put(SNIPPETS_KEY, JSON.stringify(snippets));
    await this.pref?.flush();
  }

  async deleteSnippet(id: string): Promise<void> {
    const snippets = await this.getAllSnippets();
    const filtered = snippets.filter(s => s.id !== id);
    await this.pref?.put(SNIPPETS_KEY, JSON.stringify(filtered));
    await this.pref?.flush();
  }

  async getSnippetById(id: string): Promise<CodeSnippet | null> {
    const snippets = await this.getAllSnippets();
    return snippets.find(s => s.id === id) || null;
  }
}
