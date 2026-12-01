class MailgunDelivery
  attr_accessor :settings

  def initialize(settings = {})
    @settings = settings
  end

  def deliver!(mail)
    client = Mailgun::Client.new(ENV.fetch("MAILGUN_API_KEY"))

    client.send_message(
      ENV.fetch("MAILGUN_DOMAIN"),
      {
        from: mail.from.first,
        to: mail.to,
        subject: mail.subject,
        text: mail.text_part&.decoded || mail.body.decoded,
        html: mail.html_part&.decoded
      }.compact
    )
  end
end
