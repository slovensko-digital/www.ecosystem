Capybara.register_driver :chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new(args: %w[headless=new disable-gpu disable-logging])
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.configure do |config|
  config.default_max_wait_time = 2
  config.javascript_driver = :chrome
end

# Chrome 158 refuses the origin '*' of Storage.clearDataForOrigin, which
# Capybara 3.40 sends on every reset; clear the cookies of every origin instead.
module ClearCookiesOfEveryOrigin
  def execute_cdp(cmd, params = {})
    return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    super('Network.clearBrowserCookies')
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearCookiesOfEveryOrigin)
