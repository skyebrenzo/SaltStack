class JSONTransformer
  def transform(json)
    return flatten(json, "")
  end

  def flatten(json, prefix1)
# Setting up prefix to take care of different types for same key field
       if json['principal'].is_a?(String)
         valPrincipal = json['principal']
         prefix1 = valPrincipal
       end
       if json['type'].is_a?(String)
         valType = json['type']
         prefix2 = valType
       else
         prefix2 = ""
       end
       if json['subType'].is_a?(String)
         valsubType = json['subType']
         prefix3 = valsubType
       else
         prefix3 = ""
       end
    json.keys.each do |key|
      if (key == "component" || key == "principal")
        full_path = key
      elsif prefix1.empty?
        full_path = key
      elsif !prefix1.empty? and prefix2.empty? and prefix3.empty?
        full_path = [prefix1, key].join('.')
      elsif !prefix1.empty? and !prefix2.empty? and prefix3.empty?
        full_path = [prefix1, prefix2, key].join('.')
      else
        full_path = [prefix1, prefix2, prefix3, key].join('.')
      end

# To take care of hash within json
      if json[key].is_a?(Hash)
        value = json[key]
        json.delete key
        json.merge! flatten(value, full_path)
# To take care of arrays and array of hashes
      elsif json[key].is_a?(Array)
        json[key].each_with_index do |elem,index|
        if json[key][index].is_a?(Hash)
            value = json[key][index]
            json.delete key
            json.merge! flatten(value, full_path)
          end
        end
      else
        value = json[key]
        json.delete key
        json[full_path] = value
      end
    end
    return json
  end
end