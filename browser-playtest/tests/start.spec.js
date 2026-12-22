const { test, expect } = require('@playwright/test');

test('Start Game closes the menu exactly once and begins the terminal intro', async ({ page }) => {
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));
  await page.goto('http://127.0.0.1:4173/browser-playtest/index.html');

  const panel = page.locator('#panel');
  const start = page.getByRole('button', { name: 'START GAME' });
  await expect(panel).toBeVisible();
  await expect(start).toBeEnabled();

  await start.click();
  await expect(panel).toBeHidden();
  await expect(page.locator('#state')).toHaveText('INTERFACE INITIALISING');
  await expect(page.locator('#start').evaluate(el => el.disabled)).resolves.toBe(true);
  await expect(page.locator('#game')).toBeVisible();

  // A second activation must not restart or corrupt the intro.
  await page.evaluate(() => document.getElementById('start').click());
  await expect(page.locator('#state')).toHaveText('INTERFACE INITIALISING');
  await page.waitForTimeout(300);
  expect(pageErrors, 'Browser JavaScript errors').toEqual([]);
});

test('Terminal intro reaches the Essence reveal and Enter enters the game', async ({ page }) => {
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));
  await page.goto('http://127.0.0.1:4173/browser-playtest/index.html');
  await page.getByRole('button', { name: 'START GAME' }).click();

  await expect(page.locator('#state')).toHaveText('ESSENCE AWAKENING', { timeout: 12000 });
  await expect(page.locator('#status')).toBeVisible();
  await expect(page.locator('#state')).toHaveText('ESSENCE READY', { timeout: 4000 });
  await page.keyboard.down('Enter');
  await page.waitForTimeout(80);
  await page.keyboard.up('Enter');
  await expect(page.locator('#state')).toHaveText('WORLD ACTIVE', { timeout: 3000 });
  await expect(page.locator('#status')).toContainText('ESSENCE');
  expect(pageErrors, 'Browser JavaScript errors').toEqual([]);
});
