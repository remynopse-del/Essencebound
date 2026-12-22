const { test, expect } = require('@playwright/test');

test('Start Game closes the menu and begins the terminal intro', async ({ page }) => {
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));
  await page.goto('http://127.0.0.1:4173/browser-playtest/index.html');
  await expect(page.locator('#panel')).toBeVisible();
  await page.getByRole('button', { name: 'START GAME' }).click();
  await expect(page.locator('#panel')).toBeHidden();
  await expect(page.locator('#state')).toHaveText('INTERFACE INITIALISING');
  await expect(page.locator('#game')).toBeVisible();
  await page.waitForTimeout(250);
  expect(pageErrors, 'Browser JavaScript errors').toEqual([]);
});
