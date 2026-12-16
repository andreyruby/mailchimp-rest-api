# frozen_string_literal: true

RSpec.describe MailchimpAPI::Utils::IDValidation do
  describe ".hex" do
    ["4ca5becb8d", "a4b830b", "030092c2e1f0", "7CCF816ADF6CE1B11AE09BB024A02B9B", "123"].each do |id|
      it "accepts #{id.inspect}" do
        expect(described_class.hex(id)).to eq id
      end
    end

    [nil, "", "../campaigns/1", "..", "1?count=10", "1#x", "4ca5becb8d/x", "a b", "4ca5becb8g", " 4ca5becb8d", "4ca5becb8d\n", 1.5].each do |id|
      it "raises error for #{id.inspect}" do
        expect { described_class.hex(id) }
          .to raise_error ArgumentError, "Invalid ID #{id.inspect}: must be hexadecimal"
      end
    end
  end

  describe ".numeric" do
    {42 => "42", "42" => "42", 0 => "0"}.each do |id, result|
      it "accepts #{id.inspect}" do
        expect(described_class.numeric(id)).to eq result
      end
    end

    [nil, "", "abc", "4ca5becb8d", "-1", -1, "1.0", 1.5, "../1", "1?x=1", "42\n"].each do |id|
      it "raises error for #{id.inspect}" do
        expect { described_class.numeric(id) }
          .to raise_error ArgumentError, "Invalid ID #{id.inspect}: must be numeric"
      end
    end
  end
end
