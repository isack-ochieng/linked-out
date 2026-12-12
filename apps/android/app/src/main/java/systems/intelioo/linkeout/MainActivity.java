package systems.intelioo.linkeout;

import android.app.Activity;
import android.os.Bundle;
import android.widget.Button;
import android.widget.EditText;
import android.widget.Toast;

public final class MainActivity extends Activity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        EditText companySearch = findViewById(R.id.company_search);
        Button searchButton = findViewById(R.id.search_button);

        searchButton.setOnClickListener(view -> {
            String query = companySearch.getText().toString().trim();

            if (query.isEmpty()) {
                companySearch.setError(getString(R.string.company_search_required));
                return;
            }

            Toast.makeText(
                    this,
                    getString(R.string.search_api_not_connected),
                    Toast.LENGTH_SHORT
            ).show();
        });
    }
}
